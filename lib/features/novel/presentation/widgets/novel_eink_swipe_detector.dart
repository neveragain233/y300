import 'package:flutter/widgets.dart';

/// 墨水屏模式下识别横向轻划手势并转成一次离散翻页，避免逐帧拖动残影。
///
/// 非墨水屏模式直接返回 [child]，保留原生 `PageView` 拖动与越界切章手势。
class NovelEInkSwipeDetector extends StatefulWidget {
  const NovelEInkSwipeDetector({
    super.key,
    required this.enabled,
    required this.reverse,
    required this.onTurnPage,
    required this.child,
  });

  final bool enabled;
  final bool reverse;
  final ValueChanged<int> onTurnPage;
  final Widget child;

  @override
  State<NovelEInkSwipeDetector> createState() => _NovelEInkSwipeDetectorState();
}

class _NovelEInkSwipeDetectorState extends State<NovelEInkSwipeDetector> {
  static const double _minDragDistance = 36.0;
  static const double _minFlingVelocity = 220.0;

  double _dragDeltaX = 0;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) {
        _dragDeltaX = 0;
      },
      onHorizontalDragUpdate: (details) {
        _dragDeltaX += details.primaryDelta ?? 0;
      },
      onHorizontalDragEnd: _handleDragEnd,
      onHorizontalDragCancel: () {
        _dragDeltaX = 0;
      },
      child: widget.child,
    );
  }

  void _handleDragEnd(DragEndDetails details) {
    final dx = _dragDeltaX;
    _dragDeltaX = 0;
    final velocity = details.primaryVelocity ?? 0;
    if (dx.abs() < _minDragDistance && velocity.abs() < _minFlingVelocity) {
      return;
    }
    final isSwipeLeft = dx != 0 ? dx < 0 : velocity < 0;
    final physicalReverse =
        widget.reverse != (Directionality.of(context) == TextDirection.rtl);
    final delta = (isSwipeLeft != physicalReverse) ? 1 : -1;
    widget.onTurnPage(delta);
  }
}
