import 'package:flutter/widgets.dart';
import 'package:y300/features/reader_shared/presentation/engine/reader_paged_image_fit_surface.dart';

/// 章节边界越界拉动方向。
enum ReaderChapterBoundaryDirection { previous, next }

/// 追踪阅读器首尾边界的越界拉动，在松手时触发上一章或下一章。
class ReaderChapterBoundaryController {
  ReaderChapterBoundaryController({required this.onBoundaryTriggered});

  final void Function(
    ReaderChapterBoundaryDirection direction,
    ScrollController controller,
  )
  onBoundaryTriggered;

  final Set<int> _pointers = <int>{};
  ({
    ReaderChapterBoundaryDirection direction,
    ScrollController controller,
    double distance,
  })?
  _pendingPull;

  void reset() {
    _pointers.clear();
    _pendingPull = null;
  }

  void cancelPull() {
    _pendingPull = null;
  }

  void handlePointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      _pointers.add(event.pointer);
      if (_pointers.length > 1) {
        _pendingPull = null;
      }
      return;
    }
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _pointers.remove(event.pointer);
      if (_pointers.isEmpty) {
        _finishPull();
      }
    }
  }

  void trackScrollNotification(
    ScrollNotification notification,
    ScrollController controller, {
    required bool canTurn,
    required bool hasPrevious,
    required bool hasNext,
  }) {
    if (!canTurn || _pointers.length > 1 || (!hasPrevious && !hasNext)) {
      _pendingPull = null;
      return;
    }
    final metrics = notification.metrics;
    final previousCandidate = hasPrevious
        ? _measureDirection(
            notification,
            controller,
            direction: ReaderChapterBoundaryDirection.previous,
            overscrollDelta: (overscroll) => overscroll < 0 ? -overscroll : 0,
            boundaryDistance: metrics.minScrollExtent - metrics.pixels,
          )
        : null;
    if (previousCandidate != null) {
      _pendingPull = (
        direction: ReaderChapterBoundaryDirection.previous,
        controller: controller,
        distance: previousCandidate,
      );
      return;
    }
    final nextCandidate = hasNext
        ? _measureDirection(
            notification,
            controller,
            direction: ReaderChapterBoundaryDirection.next,
            overscrollDelta: (overscroll) => overscroll > 0 ? overscroll : 0,
            boundaryDistance: metrics.pixels - metrics.maxScrollExtent,
          )
        : null;
    if (nextCandidate != null) {
      _pendingPull = (
        direction: ReaderChapterBoundaryDirection.next,
        controller: controller,
        distance: nextCandidate,
      );
      return;
    }
    if (notification is ScrollStartNotification ||
        notification is ScrollUpdateNotification) {
      _pendingPull = null;
    }
  }

  double? _measureDirection(
    ScrollNotification notification,
    ScrollController controller, {
    required ReaderChapterBoundaryDirection direction,
    required double Function(double overscroll) overscrollDelta,
    required double boundaryDistance,
  }) {
    if (notification is ScrollStartNotification) {
      return notification.dragDetails != null && boundaryDistance >= 0
          ? boundaryDistance
          : null;
    }
    if (notification is OverscrollNotification &&
        notification.dragDetails != null) {
      final delta = overscrollDelta(notification.overscroll);
      if (delta <= 0) {
        return null;
      }
      final pull = _pendingPull;
      final base =
          pull != null &&
              pull.direction == direction &&
              identical(pull.controller, controller)
          ? pull.distance
          : 0.0;
      return base + delta;
    }
    if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      return boundaryDistance >= 0 ? boundaryDistance : null;
    }
    return null;
  }

  void _finishPull() {
    final pull = _pendingPull;
    _pendingPull = null;
    if (pull == null ||
        pull.distance < ReaderPagedImageFitSurface.edgeTurnThreshold) {
      return;
    }
    onBoundaryTriggered(pull.direction, pull.controller);
  }
}
