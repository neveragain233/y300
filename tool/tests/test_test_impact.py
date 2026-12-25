import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import pre_push_check
import test_impact


def _write(path: Path, content: str = "") -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


class DirectiveExtractionTest(unittest.TestCase):
    def test_extracts_multiline_conditional_and_part_directives(self) -> None:
        source = """// leading comment
@Deprecated('use foo')
library sample.lib;

/* nested /* block */ comment */
import 'dart:async';
import 'package:y300/core/a.dart'
    if (dart.library.io) 'package:y300/core/a_io.dart'
    show Foo;
export 'src/b.dart' hide Bar;
part 'src/b_part.dart';

void main() {
  const snippet = '''
import 'package:y300/fake_should_be_ignored.dart';
part 'ignored_part.dart';
''';
  print(snippet);
}
"""
        deps, part_ofs = test_impact.extract_dart_directive_uris(source)
        self.assertEqual(
            deps,
            [
                "dart:async",
                "package:y300/core/a.dart",
                "package:y300/core/a_io.dart",
                "src/b.dart",
                "src/b_part.dart",
            ],
        )
        self.assertEqual(part_ofs, [])

    def test_extracts_part_of_uri_and_ignores_library_identifier(self) -> None:
        deps, part_ofs = test_impact.extract_dart_directive_uris(
            "part of 'parent_test.dart';\nvoid helper() {}\n"
        )
        self.assertEqual(deps, [])
        self.assertEqual(part_ofs, ["parent_test.dart"])

        deps2, part_ofs2 = test_impact.extract_dart_directive_uris(
            "part of legacy.lib;\nvoid helper() {}\n"
        )
        self.assertEqual(deps2, [])
        self.assertEqual(part_ofs2, [])


class ReverseGraphAndImpactTest(unittest.TestCase):
    def setUp(self) -> None:
        self.repo = Path(tempfile.mkdtemp()).resolve()
        self.addCleanup(lambda: __import__("shutil").rmtree(self.repo))

        _write(self.repo / "lib/core/base.dart", "class Base {}\n")
        _write(
            self.repo / "lib/core/mid.dart",
            "import 'package:y300/core/base.dart';\nclass Mid extends Base {}\n",
        )
        _write(
            self.repo / "lib/features/demo/demo_service.dart",
            "import 'package:y300/core/mid.dart';\nclass DemoService extends Mid {}\n",
        )
        _write(
            self.repo / "test/core/base_test.dart",
            "import 'package:y300/core/base.dart';\nvoid main() {}\n",
        )
        _write(
            self.repo / "test/features/demo/demo_service_test.dart",
            "import 'package:y300/features/demo/demo_service.dart';\n"
            "part 'demo_service_cases.dart';\n"
            "void main() {}\n",
        )
        _write(
            self.repo / "test/features/demo/demo_service_cases.dart",
            "part of 'demo_service_test.dart';\nvoid cases() {}\n",
        )
        _write(
            self.repo / "test/features/demo/demo_page_test.dart",
            "import 'package:y300/features/demo/demo_service.dart';\nvoid main() {}\n",
        )
        _write(
            self.repo / "test/features/demo/fixtures/sample.json",
            "{}\n",
        )
        _write(
            self.repo / "test/architecture/boundary_test.dart",
            "void main() {}\n",
        )
        self.classification = {
            "test/core/base_test.dart": "fast",
            "test/features/demo/demo_service_test.dart": "fast",
            "test/features/demo/demo_page_test.dart": "ui",
            "test/architecture/boundary_test.dart": "fast",
        }
        self.packages = [
            {"path": "packages/core_pkg", "runner": "dart"},
            {"path": "packages/ui_pkg", "runner": "flutter"},
            {"path": "packages/ui_pkg/example", "runner": "flutter"},
        ]

    def test_transitive_vs_direct_impact_and_arch_linkage(self) -> None:
        impact = test_impact.compute_impacted(
            ["lib/core/base.dart"],
            self.classification,
            self.packages,
            self.repo,
            tier="fast",
        )
        self.assertFalse(impact["fullTierRequired"])
        self.assertEqual(
            impact["impactedTests"],
            [
                "test/architecture/boundary_test.dart",
                "test/core/base_test.dart",
                "test/features/demo/demo_service_test.dart",
            ],
        )
        self.assertEqual(
            impact["directTests"],
            [
                "test/architecture/boundary_test.dart",
                "test/core/base_test.dart",
            ],
        )
        self.assertEqual(impact["impactedPackages"], [])

    def test_part_file_change_selects_parent_test(self) -> None:
        impact = test_impact.compute_impacted(
            ["test/features/demo/demo_service_cases.dart"],
            self.classification,
            self.packages,
            self.repo,
            tier="fast",
        )
        self.assertEqual(
            impact["impactedTests"],
            ["test/features/demo/demo_service_test.dart"],
        )

    def test_non_dart_fixture_change_selects_sibling_fast_tests(self) -> None:
        impact = test_impact.compute_impacted(
            ["test/features/demo/fixtures/sample.json"],
            self.classification,
            self.packages,
            self.repo,
            tier="fast",
        )
        # fixture lives in fixtures/, no sibling *_test.dart there
        self.assertEqual(impact["impactedTests"], [])

        _write(self.repo / "test/features/demo/sample.json", "{}\n")
        impact2 = test_impact.compute_impacted(
            ["test/features/demo/sample.json"],
            self.classification,
            self.packages,
            self.repo,
            tier="fast",
        )
        self.assertEqual(
            impact2["impactedTests"],
            ["test/features/demo/demo_service_test.dart"],
        )

    def test_global_trigger_forces_full_tier_and_all_packages(self) -> None:
        impact = test_impact.compute_impacted(
            ["pubspec.lock"],
            self.classification,
            self.packages,
            self.repo,
            tier="fast",
        )
        self.assertTrue(impact["fullTierRequired"])
        self.assertEqual(impact["fullTierReason"], "pubspec.lock")
        self.assertEqual(len(impact["impactedTests"]), 3)
        self.assertEqual(len(impact["impactedPackages"]), 3)

    def test_nested_example_package_is_included_with_parent(self) -> None:
        pkgs = test_impact.detect_impacted_packages(
            ["packages/ui_pkg/lib/widget.dart"], self.packages
        )
        self.assertEqual(
            [p["path"] for p in pkgs],
            ["packages/ui_pkg", "packages/ui_pkg/example"],
        )


class PrePushCheckTest(unittest.TestCase):
    def test_skips_branch_deletion_and_main_mirror(self) -> None:
        refs = pre_push_check.parse_pre_push_refs(
            f"refs/heads/main {'a' * 40} refs/heads/main {'b' * 40}\n"
            f"(delete) {test_impact.ZERO_SHA} refs/heads/old {'c' * 40}\n"
        )
        changed, reason, has_checkable = pre_push_check.collect_push_changes(
            Path("."), refs
        )
        self.assertFalse(has_checkable)
        self.assertEqual(changed, [])
        self.assertIsNone(reason)

    def test_analyze_and_tool_triggers(self) -> None:
        self.assertTrue(pre_push_check.needs_flutter_analyze(["lib/a.dart"]))
        self.assertTrue(pre_push_check.needs_flutter_analyze(["lib/l10n/app_zh.arb"]))
        self.assertTrue(pre_push_check.needs_flutter_analyze(["pubspec.yaml"]))
        self.assertFalse(pre_push_check.needs_flutter_analyze(["README.md"]))
        self.assertTrue(pre_push_check.needs_tool_tests(["tool/test_tiers.py"]))
        self.assertFalse(pre_push_check.needs_tool_tests(["lib/a.dart"]))

    def test_parser_accepts_git_remote_positional_args(self) -> None:
        args = pre_push_check.build_parser().parse_args(
            ["origin", "https://github.com/neveragain233/y300.git"]
        )
        self.assertEqual(
            args.git_args, ["origin", "https://github.com/neveragain233/y300.git"]
        )


if __name__ == "__main__":
    unittest.main()
