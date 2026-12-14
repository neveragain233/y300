import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/app/settings/eink_mode.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/core/eink/eink_paging_router.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/hardware_page_keys_provider.dart';
import 'package:y300/shared/widgets/eink_corner_paging_buttons.dart';

/// 墨水屏滚动行为：不绘制 overscroll 光效，统一钳制物理，减少整屏重绘。
class EInkScrollBehavior extends MaterialScrollBehavior {
  const EInkScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}

/// 在墨水屏模式下给滚动列表挂上硬件键路由、角标与可选边缘步进。
///
/// 模式关闭（`enabled` 为 false，或未显式传入且 [EInkModeScope] 为 false）时
/// 直接返回 [child]：不读取路由、不注册目标、不叠加任何点击层。模式切换即时
/// 生效，关闭时注销并在重新打开时重新注册。
class EInkScrollPager extends ConsumerStatefulWidget {
  const EInkScrollPager({
    super.key,
    this.controller,
    required this.child,
    this.cornerButtons = true,
    this.cornerPadding = const EdgeInsets.only(right: 12, bottom: 16),
    this.edgeTapAllowed = true,
    this.edgeTopInset = 0,
    this.edgeBottomInset = 0,
    this.syncHardwarePageKeys = false,
    this.boundaryDelegate,
    this.stepResolver,
    this.enabled,
    this.suspendInteractions = false,
  });

  final ScrollController? controller;
  final Widget child;

  /// 是否叠加右下角上下翻页角标。
  final bool cornerButtons;

  /// 角标距屏幕右下角的避让，由页面按底栏、悬浮控件与阅读控件传入。
  final EdgeInsetsGeometry cornerPadding;

  /// 边缘点击总开关；仍受外观设置里的 `eInkEdgeTapPaging` 控制，两者都开才出现。
  final bool edgeTapAllowed;

  /// 边缘层在安全区之下的额外上下避让。
  final double edgeTopInset;
  final double edgeBottomInset;

  /// 是否在激活时把阅读器硬件键开关同步给 [EInkPagingRouter]（如看帖页）。
  final bool syncHardwarePageKeys;

  /// 可选分页边界委托（用于页底翻下一页 / 末端回首楼 / 页顶翻上一页）。
  final EInkScrollPageBoundaryDelegate? boundaryDelegate;

  /// 可选整屏步长规划器（用于帖子楼层/长图对齐）。
  final EInkScrollStepResolver? stepResolver;

  /// 显式覆盖模式判断；为 null 时读 [EInkModeScope]。
  final bool? enabled;

  /// 为 true 时临时暂停边缘点击、角标、硬件翻页可见性与纵滑手势，但保持子树挂载。
  final bool suspendInteractions;

  @override
  ConsumerState<EInkScrollPager> createState() => _EInkScrollPagerState();
}

class _EInkScrollPagerState extends ConsumerState<EInkScrollPager> {
  /// 单手盲按舒适热区宽度（36dp），兼顾边缘点击命中率与正文留白。
  static const double _edgeTapWidth = 36;

  EInkPagingRouter? _router;
  EInkScrollPageHandler? _handler;
  ScrollController? _ownedController;
  ProviderSubscription<AsyncValue<bool>>? _hardwarePageKeysSetting;
  bool _active = false;
  bool _visible = false;
  bool _boundsRefreshScheduled = false;

  ScrollController get _effectiveController =>
      widget.controller ?? (_ownedController ??= ScrollController());

  bool get _enabled => widget.enabled ?? EInkModeScope.of(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMode();
  }

  @override
  void didUpdateWidget(covariant EInkScrollPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    final handler = _handler;
    if (handler != null) {
      if (!identical(oldWidget.controller, widget.controller)) {
        handler.controller = _effectiveController;
        _scheduleBoundsRefresh();
      }
      if (!identical(oldWidget.boundaryDelegate, widget.boundaryDelegate)) {
        handler.boundaryDelegate = widget.boundaryDelegate;
      }
      if (!identical(oldWidget.stepResolver, widget.stepResolver)) {
        handler.stepResolver = widget.stepResolver;
      }
    }
    if (_active &&
        oldWidget.syncHardwarePageKeys != widget.syncHardwarePageKeys) {
      if (widget.syncHardwarePageKeys) {
        _subscribeHardwarePageKeys();
      } else {
        _hardwarePageKeysSetting?.close();
        _hardwarePageKeysSetting = null;
      }
    }
    _syncMode();
    if (oldWidget.suspendInteractions != widget.suspendInteractions) {
      _updateVisibility();
    }
  }

  void _syncMode() {
    final enabled = _enabled;
    if (enabled == _active) {
      if (_active) {
        _updateVisibility();
      }
      return;
    }
    if (enabled) {
      _activate();
    } else {
      _deactivate();
    }
  }

  void _activate() {
    final router = ref.read(eInkPagingRouterProvider);
    final handler = router.createScrollHandler(
      _effectiveController,
      boundaryDelegate: widget.boundaryDelegate,
      stepResolver: widget.stepResolver,
    );
    _router = router;
    _handler = handler;
    _active = true;
    _visible = _computeVisible();
    router.register(this, handler, isVisible: _visible);
    if (widget.syncHardwarePageKeys) {
      _subscribeHardwarePageKeys();
    }
    // 首帧尺寸确定时控制器通常不会再通知，布局完成后主动补算一次边界。
    _scheduleBoundsRefresh();
  }

  void _subscribeHardwarePageKeys() {
    _hardwarePageKeysSetting?.close();
    _hardwarePageKeysSetting = ref.listenManual<AsyncValue<bool>>(
      hardwarePageKeysEnabledProvider,
      (previous, next) {
        _router?.setHardwareKeysEnabled(next.value ?? false);
      },
      fireImmediately: true,
    );
  }

  void _deactivate() {
    _hardwarePageKeysSetting?.close();
    _hardwarePageKeysSetting = null;
    _router?.unregister(this);
    _router = null;
    _handler?.dispose();
    _handler = null;
    _active = false;
    _visible = false;
  }

  bool _computeVisible() {
    if (widget.suspendInteractions) {
      return false;
    }
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }
    return TickerMode.valuesOf(context).enabled;
  }

  void _updateVisibility() {
    final visible = _computeVisible();
    if (visible == _visible) {
      return;
    }
    _visible = visible;
    _router?.setVisible(this, visible);
  }

  void _scheduleBoundsRefresh() {
    if (_boundsRefreshScheduled) {
      return;
    }
    _boundsRefreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _boundsRefreshScheduled = false;
      if (mounted && _active) {
        _handler?.refreshBounds();
      }
    });
  }

  @override
  void dispose() {
    _hardwarePageKeysSetting?.close();
    _hardwarePageKeysSetting = null;
    _router?.unregister(this);
    _router = null;
    _handler?.dispose();
    _handler = null;
    _ownedController?.dispose();
    _ownedController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final handler = _handler;
    if (!_active || handler == null) {
      return widget.child;
    }
    final showCornerButtons =
        widget.cornerButtons && ref.watch(eInkCornerButtonsProvider);
    final showEdgeTap =
        widget.edgeTapAllowed && ref.watch(eInkEdgeTapPagingProvider);
    final verticalSwipeEnabled = ref.watch(eInkVerticalSwipePagingProvider);
    final mediaPadding = MediaQuery.paddingOf(context);
    Widget scrollChild = NotificationListener<ScrollMetricsNotification>(
      onNotification: (metrics) {
        // 异步正文替换占位页后，即使还没滚动，翻页角标也要取得新的边界。
        if (metrics.depth == 0) handler.refreshBounds();
        return false;
      },
      child: widget.controller == null
          ? PrimaryScrollController(
              controller: _effectiveController,
              child: widget.child,
            )
          : widget.child,
    );
    if (verticalSwipeEnabled) {
      scrollChild = RawGestureDetector(
        behavior: HitTestBehavior.translucent,
        gestures: <Type, GestureRecognizerFactory>{
          _EInkDiscreteVerticalSwipeRecognizer:
              GestureRecognizerFactoryWithHandlers<
                _EInkDiscreteVerticalSwipeRecognizer
              >(
                () => _EInkDiscreteVerticalSwipeRecognizer(
                  isEnabled: () => !widget.suspendInteractions,
                  canPageUp: () => handler.canScrollUp,
                  onVerticalSwipe: (direction) =>
                      direction > 0 ? handler.pageDown() : handler.pageUp(),
                ),
                (instance) {
                  instance.isEnabled = () => !widget.suspendInteractions;
                  instance.canPageUp = () => handler.canScrollUp;
                  instance.onVerticalSwipe = (direction) =>
                      direction > 0 ? handler.pageDown() : handler.pageUp();
                },
              ),
        },
        child: scrollChild,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        scrollChild,
        if (showEdgeTap && !widget.suspendInteractions)
          Positioned.fill(
            child: _EInkEdgeTapOverlay(
              handler: handler,
              top: mediaPadding.top + widget.edgeTopInset,
              bottom: mediaPadding.bottom + widget.edgeBottomInset,
              width: _edgeTapWidth,
            ),
          ),
        if (showCornerButtons && !widget.suspendInteractions)
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: EInkCornerPagingButtons(
              handler: handler,
              padding: widget.cornerPadding,
            ),
          ),
      ],
    );
  }
}

/// 左右窄条边缘点击层：只在对应方向还能翻页时出现。
class _EInkEdgeTapOverlay extends StatelessWidget {
  const _EInkEdgeTapOverlay({
    required this.handler,
    required this.top,
    required this.bottom,
    required this.width,
  });

  final EInkScrollPageHandler handler;
  final double top;
  final double bottom;
  final double width;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: handler,
      builder: (context, _) {
        final canPageUp = handler.canPageUp;
        final canPageDown = handler.canPageDown;
        if (!canPageUp && !canPageDown) {
          return const SizedBox.shrink();
        }
        return Stack(
          children: [
            if (canPageUp)
              PositionedDirectional(
                start: 0,
                top: top,
                bottom: bottom,
                width: width,
                child: _EdgeTapLayer(
                  key: const Key('eink-edge-tap-previous'),
                  onTap: handler.pageUp,
                ),
              ),
            if (canPageDown)
              PositionedDirectional(
                end: 0,
                top: top,
                bottom: bottom,
                width: width,
                child: _EdgeTapLayer(
                  key: const Key('eink-edge-tap-next'),
                  onTap: handler.pageDown,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EdgeTapLayer extends StatelessWidget {
  const _EdgeTapLayer({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(behavior: HitTestBehavior.translucent, onTap: onTap);
  }
}

/// 墨水屏纵向轻划离散翻页识别器。
///
/// 在子级滚动列表超过 `touchSlop` 开始跟手滑动前提前胜出，避免电泳屏
/// 连续重绘；同时放行点按、横向滑动与列表顶部的下拉刷新手势。
class _EInkDiscreteVerticalSwipeRecognizer
    extends OneSequenceGestureRecognizer {
  _EInkDiscreteVerticalSwipeRecognizer({
    required this.isEnabled,
    required this.canPageUp,
    required this.onVerticalSwipe,
  });

  static const double _minSwipeDistance = 36.0;
  static const double _minFlingVelocity = 220.0;

  bool Function() isEnabled;
  bool Function() canPageUp;
  ValueChanged<int> onVerticalSwipe;

  int? _pointer;
  Offset _startPosition = Offset.zero;
  bool _accepted = false;
  VelocityTracker? _velocityTracker;

  @override
  String get debugDescription => 'einkDiscreteVerticalSwipe';

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (!isEnabled()) {
      resolve(GestureDisposition.rejected);
      return;
    }
    if (_pointer != null) {
      stopTrackingPointer(event.pointer);
      resolve(GestureDisposition.rejected);
      _reset();
      return;
    }
    _pointer = event.pointer;
    _startPosition = event.position;
    _accepted = false;
    _velocityTracker = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.position);
    startTrackingPointer(event.pointer, event.transform);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event.pointer != _pointer) {
      return;
    }
    if (event is PointerMoveEvent) {
      _velocityTracker?.addPosition(event.timeStamp, event.position);
      if (_accepted) {
        return;
      }
      final delta = event.position - _startPosition;
      final slop = gestureSettings?.touchSlop ?? kTouchSlop;
      final claimDistance = (slop * 0.65).clamp(8.0, 14.0);
      if (delta.dx.abs() >= claimDistance && delta.dx.abs() >= delta.dy.abs()) {
        resolve(GestureDisposition.rejected);
        stopTrackingPointer(event.pointer);
        _reset();
        return;
      }
      if (delta.dy.abs() >= claimDistance &&
          delta.dy.abs() > delta.dx.abs() * 1.2) {
        if (delta.dy > 0 && !canPageUp()) {
          resolve(GestureDisposition.rejected);
          stopTrackingPointer(event.pointer);
          _reset();
          return;
        }
        _accepted = true;
        resolve(GestureDisposition.accepted);
      }
    } else if (event is PointerUpEvent) {
      _velocityTracker?.addPosition(event.timeStamp, event.position);
      final delta = event.position - _startPosition;
      final vy = _velocityTracker?.getVelocity().pixelsPerSecond.dy ?? 0;
      final accepted = _accepted;
      stopTrackingPointer(event.pointer);
      if (!accepted) {
        resolve(GestureDisposition.rejected);
      } else if (delta.dy.abs() >= _minSwipeDistance ||
          vy.abs() >= _minFlingVelocity) {
        final swipeUp = delta.dy != 0 ? delta.dy < 0 : vy < 0;
        onVerticalSwipe(swipeUp ? 1 : -1);
      }
      _reset();
    } else if (event is PointerCancelEvent) {
      stopTrackingPointer(event.pointer);
      resolve(GestureDisposition.rejected);
      _reset();
    }
  }

  @override
  void rejectGesture(int pointer) {
    super.rejectGesture(pointer);
    if (pointer == _pointer) {
      stopTrackingPointer(pointer);
      _reset();
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _reset();
  }

  @override
  void dispose() {
    _reset();
    super.dispose();
  }

  void _reset() {
    _pointer = null;
    _accepted = false;
    _velocityTracker = null;
  }
}
