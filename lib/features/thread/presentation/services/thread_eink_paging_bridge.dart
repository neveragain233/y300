import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:y300/core/eink/eink_paging_router.dart';
import 'package:y300/core/media/device_display_profile.dart';
import 'package:y300/features/thread/domain/services/thread_viewport_page_step_planner.dart';
import 'package:y300/features/thread/presentation/services/thread_floor_navigation_coordinator.dart';

/// 帖子详情页的墨水屏翻页桥接：
/// 1. 在页顶/页底衔接“上一页 / 下一页 / 回首楼 / 尾部补取”；
/// 2. 结合真实楼层边界、已挂载图片与 7 寸方屏参数规划整屏翻页落点。
final class ThreadEInkPagingBridge implements EInkScrollPageBoundaryDelegate {
  ThreadEInkPagingBridge({
    required this.readPage,
    required this.floorNavigation,
    required this.bottomControlsOcclusion,
    required Future<void> Function() onNextPage,
    required Future<void> Function() onPreviousPage,
    required Future<void> Function() onReturnToFirstPost,
    required VoidCallback onTailPending,
    ThreadViewportPageStepPlanner planner =
        const ThreadViewportPageStepPlanner(),
  }) : _onNextPage = onNextPage,
       _onPreviousPage = onPreviousPage,
       _onReturnToFirstPost = onReturnToFirstPost,
       _onTailPending = onTailPending,
       _planner = planner;

  final ThreadFloorPage? Function() readPage;
  final ThreadFloorNavigationCoordinator floorNavigation;
  final double Function() bottomControlsOcclusion;
  final Future<void> Function() _onNextPage;
  final Future<void> Function() _onPreviousPage;
  final Future<void> Function() _onReturnToFirstPost;
  final VoidCallback _onTailPending;
  final ThreadViewportPageStepPlanner _planner;

  @override
  bool get hasPreviousPage => readPage()?.hasPrevious ?? false;

  @override
  bool get hasNextPage => readPage()?.hasNext ?? false;

  @override
  bool get isLoadingPage {
    final page = readPage();
    return page == null || page.loading || floorNavigation.isLoadingAdjacent;
  }

  @override
  bool get tailPending => readPage()?.tailPending ?? false;

  @override
  bool get atThreadEnd {
    final page = readPage();
    return page != null &&
        page.pids.isNotEmpty &&
        !page.loading &&
        !page.hasNext &&
        !page.tailPending;
  }

  @override
  Future<void> onNextPage() {
    floorNavigation.cancel();
    return _onNextPage();
  }

  @override
  Future<void> onPreviousPage() {
    floorNavigation.cancel();
    return _onPreviousPage();
  }

  @override
  Future<void> onReturnToFirstPost() {
    floorNavigation.cancel();
    return _onReturnToFirstPost();
  }

  @override
  void onTailPending() {
    _onTailPending();
  }

  double? resolveStep({
    required ScrollPosition position,
    required bool forward,
  }) {
    floorNavigation.cancel();
    final reader = floorNavigation.geometryReader;
    final viewportSize = reader?.viewportSize;
    final rawHeight = viewportSize?.height ?? position.viewportDimension;
    final rawWidth = viewportSize?.width ?? 0.0;
    if (!rawHeight.isFinite || rawHeight <= 0) {
      return null;
    }
    final topOcclusion = math.max(0.0, reader?.topOcclusion ?? 0.0);
    final bottomOcclusion = math.max(0.0, bottomControlsOcclusion());
    final effectiveHeight = math.max(
      120.0,
      rawHeight - topOcclusion - bottomOcclusion,
    );
    final device = ThreadViewportDeviceProfile.detect(
      viewportWidth: rawWidth > 0 ? rawWidth : rawHeight,
      effectiveViewportHeight: effectiveHeight,
      shortestSideInches: DeviceDisplayProfileStore.current?.shortestSideInches,
    );
    return _planner.planNextOffset(
      currentPixels: position.pixels,
      minExtent: position.minScrollExtent,
      maxExtent: position.maxScrollExtent,
      forward: forward,
      device: device,
      floors: reader?.mountedFloorBoxes() ?? const <ThreadViewportFloorBox>[],
      images: reader?.mountedImageBoxes() ?? const <ThreadViewportImageBox>[],
    );
  }
}
