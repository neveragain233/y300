#!/usr/bin/env python3
"""Reverse-import impact analysis for Dart test selection.

Builds a repository-wide reverse dependency graph from Dart header directives
(``import``, ``export``, ``part``, and ``part of``) using only the Python
standard library, then maps changed paths to impacted tests and packages.
"""

from __future__ import annotations

import os
import re
import subprocess
from collections import defaultdict, deque
from pathlib import Path
from typing import Dict, List, Mapping, Optional, Sequence, Set, Tuple

ZERO_SHA = "0" * 40
FULL_TIER_TRIGGER_EXACT = frozenset(
    {
        "pubspec.yaml",
        "pubspec.lock",
        "l10n.yaml",
        "analysis_options.yaml",
        "tool/test_tiers.py",
        "tool/test_tiers.json",
        "tool/test_impact.py",
    }
)
FULL_TIER_TRIGGER_PREFIXES = ("lib/l10n/",)
ARCH_TRIGGER_PREFIXES = (
    "lib/",
    "packages/",
    "test/test_support/",
    "test/support/",
)
SKIP_DIRS = frozenset({".dart_tool", ".git", "build"})

_PACKAGE_SCHEME_RE = re.compile(r"^[a-zA-Z][a-zA-Z0-9+.-]*:")
_DIRECTIVE_KEYWORDS = frozenset({"import", "export", "part", "library"})
_IDENT_CHAR_RE = re.compile(r"[A-Za-z0-9_$]")


def _normalize_rel_path(raw: str) -> str:
    value = raw.strip().replace("\\", "/")
    while value.startswith("./"):
        value = value[2:]
    return value


def _skip_ws_and_comments(source: str, index: int) -> int:
    length = len(source)
    while index < length:
        ch = source[index]
        if ch.isspace():
            index += 1
            continue
        if source.startswith("//", index):
            end = source.find("\n", index + 2)
            index = length if end < 0 else end + 1
            continue
        if source.startswith("/*", index):
            depth = 1
            index += 2
            while index < length and depth > 0:
                if source.startswith("/*", index):
                    depth += 1
                    index += 2
                elif source.startswith("*/", index):
                    depth -= 1
                    index += 2
                else:
                    index += 1
            continue
        break
    return index


def _read_string_literal(source: str, index: int) -> Tuple[str, int]:
    """Read a Dart single/double/triple/raw quoted string starting at index."""
    length = len(source)
    raw = False
    if (
        source[index] == "r"
        and index + 1 < length
        and source[index + 1] in ("'", '"')
    ):
        raw = True
        index += 1
    quote = source[index]
    if source.startswith(quote * 3, index):
        delimiter = quote * 3
    else:
        delimiter = quote
    index += len(delimiter)
    start = index
    while index < length and not source.startswith(delimiter, index):
        if not raw and source[index] == "\\":
            index += 2
        else:
            index += 1
    value = source[start:index]
    if index < length:
        index += len(delimiter)
    return value, index


def _read_identifier(source: str, index: int) -> Tuple[str, int]:
    length = len(source)
    start = index
    while index < length and _IDENT_CHAR_RE.match(source[index]):
        index += 1
    return source[start:index], index


def _skip_balanced_parens(source: str, index: int) -> int:
    length = len(source)
    depth = 1
    index += 1
    while index < length and depth > 0:
        index = _skip_ws_and_comments(source, index)
        if index >= length:
            break
        ch = source[index]
        if ch in ("'", '"') or (
            ch == "r" and index + 1 < length and source[index + 1] in ("'", '"')
        ):
            _, index = _read_string_literal(source, index)
        elif ch == "(":
            depth += 1
            index += 1
        elif ch == ")":
            depth -= 1
            index += 1
        else:
            index += 1
    return index


def _skip_annotation(source: str, index: int) -> int:
    """Skip a leading ``@annotation`` or ``@annotation(...)`` token sequence."""
    length = len(source)
    index += 1  # consume '@'
    while index < length:
        index = _skip_ws_and_comments(source, index)
        _, index = _read_identifier(source, index)
        index = _skip_ws_and_comments(source, index)
        if index < length and source[index] == ".":
            index += 1
            continue
        break
    index = _skip_ws_and_comments(source, index)
    if index < length and source[index] == "(":
        index = _skip_balanced_parens(source, index)
    return index


def extract_dart_directive_uris(source: str) -> Tuple[List[str], List[str]]:
    """Extract URIs from Dart header directives only.

    Stops at the first non-directive top-level declaration so strings embedded
    in test fixtures are never treated as real dependencies.
    Returns ``(imports_exports_parts, part_ofs)``.
    """
    # Strip UTF-8 BOM if present.
    index = 1 if source.startswith("\ufeff") else 0
    length = len(source)
    deps: List[str] = []
    part_ofs: List[str] = []

    while index < length:
        index = _skip_ws_and_comments(source, index)
        if index >= length:
            break
        if source[index] == "@":
            index = _skip_annotation(source, index)
            continue

        word, next_index = _read_identifier(source, index)
        if word not in _DIRECTIVE_KEYWORDS:
            break

        index = next_index
        is_part_of = False
        uris: List[str] = []
        paren_depth = 0

        if word == "part":
            lookahead = _skip_ws_and_comments(source, index)
            next_word, after_word = _read_identifier(source, lookahead)
            if next_word == "of":
                is_part_of = True
                index = after_word

        while index < length:
            index = _skip_ws_and_comments(source, index)
            if index >= length:
                break
            ch = source[index]
            if ch == ";" and paren_depth == 0:
                index += 1
                break
            if ch == "(":
                paren_depth += 1
                index += 1
                continue
            if ch == ")":
                if paren_depth > 0:
                    paren_depth -= 1
                index += 1
                continue
            if ch in ("'", '"') or (
                ch == "r"
                and index + 1 < length
                and source[index + 1] in ("'", '"')
            ):
                literal, index = _read_string_literal(source, index)
                if paren_depth == 0:
                    uris.append(literal)
                continue
            index += 1

        if word == "library":
            continue
        if is_part_of:
            part_ofs.extend(uris)
        else:
            deps.extend(uris)

    return deps, part_ofs


def resolve_dart_uri(
    repo_root: Path, source_rel: str, uri: str
) -> Optional[str]:
    """Resolve a Dart directive URI to a repo-relative POSIX path if local."""
    if not uri or uri.startswith("dart:"):
        return None

    root = repo_root.resolve()
    if uri.startswith("package:y300/"):
        rel = "lib/" + uri[len("package:y300/") :]
        candidate = (root / rel).resolve()
    elif uri.startswith("package:"):
        pkg, sep, rest = uri[len("package:") :].partition("/")
        if not sep or not pkg or not rest:
            return None
        candidate = (root / "packages" / pkg / "lib" / rest).resolve()
    elif _PACKAGE_SCHEME_RE.match(uri):
        return None
    else:
        source_path = root / _normalize_rel_path(source_rel)
        candidate = (source_path.parent / uri).resolve()

    try:
        rel_path = candidate.relative_to(root).as_posix()
    except ValueError:
        return None
    return rel_path if candidate.is_file() else None


def _iter_dart_files(repo_root: Path, roots: Sequence[str]) -> List[Path]:
    files: List[Path] = []
    for folder in roots:
        base = repo_root / folder
        if not base.is_dir():
            continue
        for dirpath, dirnames, filenames in os.walk(base):
            dirnames[:] = [name for name in dirnames if name not in SKIP_DIRS]
            for filename in filenames:
                if filename.endswith(".dart"):
                    files.append(Path(dirpath) / filename)
    return files


def build_reverse_dependency_graph(
    repo_root: Path,
    roots: Sequence[str] = ("lib", "test", "packages"),
) -> Dict[str, Set[str]]:
    """Build ``target_rel -> {dependents_rel}`` across the repository."""
    root = repo_root.resolve()
    reverse: Dict[str, Set[str]] = defaultdict(set)

    for dart_file in _iter_dart_files(root, roots):
        try:
            source_rel = dart_file.resolve().relative_to(root).as_posix()
            content = dart_file.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        deps, part_ofs = extract_dart_directive_uris(content)
        for uri in deps:
            target = resolve_dart_uri(root, source_rel, uri)
            if target:
                reverse[target].add(source_rel)
        for uri in part_ofs:
            parent = resolve_dart_uri(root, source_rel, uri)
            if parent:
                reverse[source_rel].add(parent)

    return reverse


def detect_impacted_packages(
    changed_files: Sequence[str],
    packages: Sequence[Mapping[str, str]],
) -> List[Dict[str, str]]:
    """Return configured packages affected by ``changed_files``."""
    normalized = [_normalize_rel_path(path) for path in changed_files if path.strip()]
    if any(path in ("pubspec.yaml", "pubspec.lock") for path in normalized):
        return [
            {"path": str(pkg["path"]), "runner": str(pkg.get("runner", "dart"))}
            for pkg in packages
        ]

    pkg_paths = [str(pkg["path"]).rstrip("/") for pkg in packages]
    directly_changed_pkgs: Set[str] = set()
    for path in normalized:
        for pkg_path in pkg_paths:
            if path == pkg_path or path.startswith(pkg_path + "/"):
                directly_changed_pkgs.add(pkg_path)

    impacted: List[Dict[str, str]] = []
    for pkg in packages:
        pkg_path = str(pkg["path"]).rstrip("/")
        if any(
            pkg_path == changed or pkg_path.startswith(changed + "/")
            for changed in directly_changed_pkgs
        ):
            impacted.append(
                {"path": pkg_path, "runner": str(pkg.get("runner", "dart"))}
            )
    return impacted


def _run_git(repo_root: Path, args: Sequence[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["git", *args],
        cwd=repo_root,
        text=True,
        capture_output=True,
    )


def _split_lines(output: str) -> List[str]:
    return sorted({_normalize_rel_path(line) for line in output.splitlines() if line.strip()})


def git_changed_files(
    repo_root: Path,
    *,
    base: Optional[str] = None,
    head: Optional[str] = None,
) -> Tuple[List[str], Optional[str]]:
    """Return ``(changed_files, fallback_reason)`` for a git range or worktree."""
    if base is not None:
        effective_head = head or "HEAD"
        if not base or base == ZERO_SHA:
            head_rev = _run_git(repo_root, ["rev-parse", effective_head])
            head_sha = head_rev.stdout.strip() if head_rev.returncode == 0 else ""
            for ref in ("origin/personal", "origin/main", "main"):
                mb = _run_git(repo_root, ["merge-base", ref, effective_head])
                if mb.returncode == 0:
                    mb_sha = mb.stdout.strip()
                    if mb_sha and mb_sha != head_sha:
                        diff = _run_git(
                            repo_root, ["diff", "--name-only", f"{mb_sha}...{effective_head}"]
                        )
                        if diff.returncode == 0:
                            return _split_lines(diff.stdout), None
            return [], "new_branch_without_base"

        check = _run_git(repo_root, ["cat-file", "-e", f"{base}^{{commit}}"])
        if check.returncode != 0:
            return [], f"unreachable_base:{base}"

        diff = _run_git(repo_root, ["diff", "--name-only", f"{base}...{effective_head}"])
        if diff.returncode != 0:
            diff = _run_git(repo_root, ["diff", "--name-only", f"{base}..{effective_head}"])
        if diff.returncode != 0:
            return [], f"diff_failed:{base}..{effective_head}"
        return _split_lines(diff.stdout), None

    if head is not None:
        diff = _run_git(
            repo_root, ["diff-tree", "--no-commit-id", "--name-only", "-r", "--root", head]
        )
        if diff.returncode != 0:
            return [], f"diff_tree_failed:{head}"
        return _split_lines(diff.stdout), None

    tracked = _run_git(repo_root, ["diff", "--name-only", "HEAD"])
    untracked = _run_git(repo_root, ["ls-files", "--others", "--exclude-standard"])
    combined: Set[str] = set()
    if tracked.returncode == 0:
        combined.update(_split_lines(tracked.stdout))
    if untracked.returncode == 0:
        combined.update(_split_lines(untracked.stdout))
    return sorted(combined), None


def _full_tier_trigger(changed_files: Sequence[str]) -> Optional[str]:
    for path in changed_files:
        if path in FULL_TIER_TRIGGER_EXACT:
            return path
        if any(path.startswith(prefix) for prefix in FULL_TIER_TRIGGER_PREFIXES):
            return path
    return None


def compute_impacted(
    changed_files: Sequence[str],
    classification: Mapping[str, str],
    packages: Sequence[Mapping[str, str]],
    repo_root: Path,
    *,
    tier: str = "fast",
    fallback_reason: Optional[str] = None,
    reverse_graph: Optional[Mapping[str, Set[str]]] = None,
) -> Dict[str, object]:
    """Compute impacted tests and packages for the requested tier."""
    normalized = sorted({_normalize_rel_path(p) for p in changed_files if p.strip()})
    if tier == "all":
        tier_set = set(classification.keys())
    else:
        tier_set = {path for path, value in classification.items() if value == tier}
    arch_tests = {path for path in tier_set if path.startswith("test/architecture/")}
    impacted_packages = detect_impacted_packages(normalized, packages)

    reason = fallback_reason or _full_tier_trigger(normalized)
    if reason:
        direct_tests = sorted(({p for p in normalized if p in tier_set}) | arch_tests)
        return {
            "changedFiles": normalized,
            "tier": tier,
            "fullTierRequired": True,
            "fullTierReason": reason,
            "impactedTests": sorted(tier_set),
            "directTests": direct_tests,
            "impactedPackages": impacted_packages,
        }

    graph = (
        reverse_graph
        if reverse_graph is not None
        else build_reverse_dependency_graph(repo_root)
    )
    distances: Dict[str, int] = {}
    queue: deque[Tuple[str, int]] = deque()

    def seed(path: str) -> None:
        if path not in distances:
            distances[path] = 0
            queue.append((path, 0))

    for path in normalized:
        seed(path)
        if path.startswith("test/") and not path.endswith(".dart"):
            sibling_dir = (repo_root / path).parent
            if sibling_dir.is_dir():
                root_resolved = repo_root.resolve()
                for candidate in sibling_dir.glob("*_test.dart"):
                    rel = candidate.resolve().relative_to(root_resolved).as_posix()
                    if rel in tier_set:
                        seed(rel)

    while queue:
        current, depth = queue.popleft()
        for dependent in graph.get(current, ()):
            if dependent not in distances:
                distances[dependent] = depth + 1
                queue.append((dependent, depth + 1))

    include_arch = any(
        path.startswith(prefix)
        for path in normalized
        for prefix in ARCH_TRIGGER_PREFIXES
    )
    extra_arch = arch_tests if include_arch else set()

    impacted_tests = sorted(
        {path for path in distances if path in tier_set} | extra_arch
    )
    direct_tests = sorted(
        {path for path, depth in distances.items() if depth <= 1 and path in tier_set}
        | extra_arch
    )
    return {
        "changedFiles": normalized,
        "tier": tier,
        "fullTierRequired": False,
        "fullTierReason": None,
        "impactedTests": impacted_tests,
        "directTests": direct_tests,
        "impactedPackages": impacted_packages,
    }
