#!/usr/bin/env python3
"""Lightweight local pre-push check backed by reverse-import test impact.

Install as ``.git/hooks/pre-push`` with::

    python3 tool/pre_push_check.py --install-hook

Bypass once with ``Y300_SKIP_PRE_PUSH=1 git push ...`` when genuinely needed.
"""

from __future__ import annotations

import argparse
import os
import stat
import subprocess
import sys
import time
from pathlib import Path
from typing import List, Optional, Sequence, Tuple

TOOL_DIR = Path(__file__).resolve().parent
if str(TOOL_DIR) not in sys.path:
    sys.path.insert(0, str(TOOL_DIR))

import test_impact
import test_tiers

REPO_ROOT = TOOL_DIR.parent
DIRECT_FALLBACK_LIMIT = 60
ANALYZE_TRIGGER_SUFFIXES = (".dart", ".arb")
ANALYZE_TRIGGER_EXACT = frozenset(
    {"pubspec.yaml", "pubspec.lock", "analysis_options.yaml", "l10n.yaml"}
)
SKIP_REFS = frozenset({"refs/heads/main"})

HOOK_SCRIPT = """#!/bin/sh
set -eu
ROOT="$(git rev-parse --show-toplevel)"
exec python3 "$ROOT/tool/pre_push_check.py" "$@"
"""


def install_hook(repo_root: Path = REPO_ROOT) -> Path:
    hook_path = repo_root / ".git" / "hooks" / "pre-push"
    hook_path.parent.mkdir(parents=True, exist_ok=True)
    hook_path.write_text(HOOK_SCRIPT, encoding="utf-8")
    mode = hook_path.stat().st_mode
    hook_path.chmod(mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
    return hook_path


def parse_pre_push_refs(stdin_text: str) -> List[Tuple[str, str, str, str]]:
    """Parse ``<local_ref> <local_sha> <remote_ref> <remote_sha>`` lines."""
    entries: List[Tuple[str, str, str, str]] = []
    for raw_line in stdin_text.splitlines():
        parts = raw_line.strip().split()
        if len(parts) == 4:
            entries.append((parts[0], parts[1], parts[2], parts[3]))
    return entries


def collect_push_changes(
    repo_root: Path,
    refs: Sequence[Tuple[str, str, str, str]],
) -> Tuple[List[str], Optional[str], bool]:
    """Return ``(changed_files, fallback_reason, has_checkable_ref)``."""
    changed: set[str] = set()
    fallback_reason: Optional[str] = None
    has_checkable = False

    for local_ref, local_sha, _remote_ref, remote_sha in refs:
        if local_sha == test_impact.ZERO_SHA:
            continue
        if local_ref in SKIP_REFS:
            continue
        has_checkable = True
        files, reason = test_impact.git_changed_files(
            repo_root,
            base=remote_sha,
            head=local_sha,
        )
        changed.update(files)
        if reason and fallback_reason is None:
            fallback_reason = reason

    return sorted(changed), fallback_reason, has_checkable


def needs_flutter_analyze(changed_files: Sequence[str]) -> bool:
    for path in changed_files:
        if path in ANALYZE_TRIGGER_EXACT:
            return True
        if path.endswith(ANALYZE_TRIGGER_SUFFIXES):
            return True
    return False


def needs_tool_tests(changed_files: Sequence[str]) -> bool:
    return any(path.startswith("tool/") for path in changed_files)


def _run_step(
    label: str, command: Sequence[str], *, cwd: Path, dry_run: bool
) -> int:
    print(f"[pre-push] {label}: {' '.join(command)}", flush=True)
    if dry_run:
        return 0
    return subprocess.run(command, cwd=cwd).returncode


def run_checks(
    changed_files: Sequence[str],
    *,
    fallback_reason: Optional[str] = None,
    dry_run: bool = False,
    repo_root: Path = REPO_ROOT,
) -> int:
    started = time.monotonic()
    if not changed_files and fallback_reason is None:
        print("[pre-push] 无文件变更，跳过检查。", flush=True)
        return 0

    print(
        f"[pre-push] 检测到 {len(changed_files)} 个变更文件"
        + (f"（兜底原因：{fallback_reason}）" if fallback_reason else "")
        + "。",
        flush=True,
    )

    if (
        _run_step(
            "校验测试清单",
            [sys.executable, str(repo_root / "tool" / "test_tiers.py"), "check"],
            cwd=repo_root,
            dry_run=dry_run,
        )
        != 0
    ):
        return 1

    if needs_tool_tests(changed_files):
        if (
            _run_step(
                "运行工具脚本单测",
                [sys.executable, "-m", "unittest", "discover", "-s", "tool/tests"],
                cwd=repo_root,
                dry_run=dry_run,
            )
            != 0
        ):
            return 1

    if needs_flutter_analyze(changed_files) or fallback_reason is not None:
        if (
            _run_step(
                "静态分析",
                ["flutter", "analyze", "--no-pub"],
                cwd=repo_root,
                dry_run=dry_run,
            )
            != 0
        ):
            return 1

    manifest = test_tiers.load_manifest()
    classification = test_tiers.classify(manifest)
    packages = test_tiers._manifest_packages(manifest)
    impact = test_impact.compute_impacted(
        changed_files,
        classification,
        packages,
        repo_root,
        tier="fast",
        fallback_reason=fallback_reason,
    )

    impacted_tests = list(impact["impactedTests"])  # type: ignore[arg-type]
    direct_tests = list(impact["directTests"])  # type: ignore[arg-type]
    impacted_packages = list(impact["impactedPackages"])  # type: ignore[arg-type]
    full_required = bool(impact["fullTierRequired"])

    if full_required or len(impacted_tests) > DIRECT_FALLBACK_LIMIT:
        reason = (
            f"触发全局范围（{impact['fullTierReason']}）"
            if full_required
            else f"受影响快速测试共 {len(impacted_tests)} 个，超过阈值 {DIRECT_FALLBACK_LIMIT}"
        )
        print(
            f"[pre-push] {reason}；本地先执行 {len(direct_tests)} 个直接关联及架构测试。"
            " 推送后由远端持续集成或手动执行 python3 tool/test_tiers.py fast 覆盖全量。",
            flush=True,
        )
        selected = direct_tests
    else:
        selected = impacted_tests

    if selected:
        if test_tiers.run_flutter_tests(
            selected, timings=None, concurrency=None, dry_run=dry_run
        ) != 0:
            return 1
    else:
        print("[pre-push] 无受影响的快速测试。", flush=True)

    if impacted_packages:
        pkg_paths = [str(pkg["path"]) for pkg in impacted_packages]
        print(
            f"[pre-push] 运行受影响子包测试：{', '.join(pkg_paths)}",
            flush=True,
        )
        if test_tiers.run_packages(
            manifest, dry_run=dry_run, only_paths=pkg_paths
        ) != 0:
            return 1

    elapsed = time.monotonic() - started
    print(f"[pre-push] 检查完成（耗时 {elapsed:.1f}s）。", flush=True)
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Run lightweight pre-push checks based on Dart import impact."
    )
    parser.add_argument(
        "--install-hook",
        action="store_true",
        help="install .git/hooks/pre-push in the current repository",
    )
    parser.add_argument("--base", help="explicit base commit/ref for manual runs")
    parser.add_argument("--head", help="explicit head commit/ref for manual runs")
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="print checks and selected tests without executing them",
    )
    # Git passes "<remote_name> <remote_url>" as positional arguments to pre-push hooks.
    parser.add_argument("git_args", nargs="*", help=argparse.SUPPRESS)
    return parser


def main(argv: Optional[Sequence[str]] = None) -> int:
    args = build_parser().parse_args(list(sys.argv[1:] if argv is None else argv))

    if args.install_hook:
        path = install_hook(REPO_ROOT)
        print(f"已安装推送前钩子：{path}")
        return 0

    if os.environ.get("Y300_SKIP_PRE_PUSH") == "1":
        print("[pre-push] 已通过 Y300_SKIP_PRE_PUSH=1 跳过检查。")
        return 0

    if args.base is not None or args.head is not None:
        changed, reason = test_impact.git_changed_files(
            REPO_ROOT, base=args.base, head=args.head
        )
        return run_checks(
            changed, fallback_reason=reason, dry_run=args.dry_run, repo_root=REPO_ROOT
        )

    if sys.stdin.isatty():
        changed, reason = test_impact.git_changed_files(REPO_ROOT)
        return run_checks(
            changed, fallback_reason=reason, dry_run=args.dry_run, repo_root=REPO_ROOT
        )

    refs = parse_pre_push_refs(sys.stdin.read())
    if not refs:
        return 0
    changed, reason, has_checkable = collect_push_changes(REPO_ROOT, refs)
    if not has_checkable:
        print("[pre-push] 本次仅涉及分支删除或 main 镜像同步，跳过检查。")
        return 0
    return run_checks(
        changed, fallback_reason=reason, dry_run=args.dry_run, repo_root=REPO_ROOT
    )


if __name__ == "__main__":
    sys.exit(main())
