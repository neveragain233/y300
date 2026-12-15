import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/features/library_shared/domain/models/reader_corner_dock_side.dart';
import 'package:y300/features/library_shared/presentation/reader/reader.dart';
import 'package:y300/features/library_shared/presentation/reader/reader_corner_dock_location.dart';
import 'package:y300/features/novel/presentation/controllers/novel_chapter_interactions_dock_controller.dart';

class NovelReaderScaffold extends ConsumerWidget {
  const NovelReaderScaffold({
    super.key,
    required this.controller,
    required this.statusVariant,
    required this.suspendSemantics,
    required this.bottomBar,
    required this.chapterDock,
    required this.body,
  });

  final ReaderOverlayController controller;
  final ReaderReadingStatusBarVariant statusVariant;
  final bool suspendSemantics;
  final ReaderBottomBarConfig? bottomBar;
  final Widget? chapterDock;
  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final side = ref
        .watch(novelChapterInteractionsDockControllerProvider)
        .value
        ?.side;
    final config = bottomBar;
    return Scaffold(
      key: const Key('novel-reader-page'),
      extendBody: true,
      // 菜单高度只参与提示布局，正文始终沿用阅读区域的安全区。
      body: MediaQuery(
        data: MediaQuery.of(context).removeViewInsets(removeBottom: true),
        child: body,
      ),
      bottomNavigationBar: config == null
          ? null
          : _NovelBottomBar(
              controller: controller,
              config: config,
              suspendSemantics: suspendSemantics,
            ),
      floatingActionButton: chapterDock,
      floatingActionButtonLocation: ReaderCornerDockLocation(
        side ?? ReaderCornerDockSide.right,
        bottomClearance: ReaderReadingStatusBarLayout.dockClearanceForVariant(
          context,
          statusVariant,
        ),
      ),
      floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
    );
  }
}

/// 底栏随顶栏同步开合，页面外壳以当前可见高度避让浮动提示。
class _NovelBottomBar extends StatelessWidget {
  const _NovelBottomBar({
    required this.controller,
    required this.config,
    required this.suspendSemantics,
  });

  final ReaderOverlayController controller;
  final ReaderBottomBarConfig config;
  final bool suspendSemantics;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      child: ReaderBottomOverlayPanel(config: config),
      builder: (context, panel) {
        final visible = controller.isMenuVisible;
        // 打开来源帖时保持滑块的语义父节点稳定。
        return Semantics(
          container: true,
          excludeSemantics: !visible || suspendSemantics,
          child: ExcludeFocus(
            excluding: !visible,
            child: IgnorePointer(
              key: const Key('shared-reader-bottom-overlay-hit-test-gate'),
              ignoring: !visible,
              child: SizeTransition(
                key: const Key('shared-reader-bottom-overlay'),
                sizeFactor: controller.menuAnimation,
                alignment: Alignment.topCenter,
                child: panel,
              ),
            ),
          ),
        );
      },
    );
  }
}
