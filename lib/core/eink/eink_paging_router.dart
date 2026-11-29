import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/eink/eink_hardware_page_keys.dart';
import 'package:y300/core/eink/eink_page_ripple.dart';

/// 可被硬件翻页键与角标驱动的目标：阅读器、横向分页或滚动列表。
///
/// [canPageUp] 与 [canPageDown] 供角标与边缘层决定是否出现、是否禁用；
/// 实体键仍直接调用 [pageUp]/[pageDown]，由实现自行在边界上退化为无操作。
abstract interface class EInkPageHandler {
  bool get canPageUp;

  bool get canPageDown;

  void pageUp();

  void pageDown();
}

enum EInkCornerDownAction { pageDown, nextPage, firstPost }

enum EInkCornerUpAction { pageUp, previousPage }

/// 滚动翻页器在页顶/页底的跨页与回首楼委托（如帖子多页浏览）。
abstract interface class EInkScrollPageBoundaryDelegate {
  bool get hasPreviousPage;

  bool get hasNextPage;

  bool get isLoadingPage;

  bool get atThreadEnd;

  bool get tailPending;

  Future<void> onNextPage();

  Future<void> onPreviousPage();

  Future<void> onReturnToFirstPost();

  void onTailPending();
}

/// 可选步长规划器：根据当前滚动位置与方向返回目标偏移；返回 null 时回退默认 85% 屏步长。
typedef EInkScrollStepResolver = double? Function({
  required ScrollPosition position,
  required bool forward,
});

class _EInkPageEntry {
  _EInkPageEntry({
    required this.token,
    required this.handler,
    required this.isVisible,
  });

  final Object token;
  final EInkPageHandler handler;
  bool isVisible;
}

/// 硬件翻页键与边缘步进的仲裁器。
///
/// 页面按打开顺序注册，按键只交给最后注册且可见的目标。
class EInkPagingRouter {
  EInkPagingRouter(this._keys, this._ripple);

  /// 同一次按键回弹内只放行一次；墨水屏上连续重复事件既无意义又会重绘。
  static const Duration _keyDebounce = Duration(milliseconds: 180);

  final EInkHardwarePageKeysService _keys;
  final EInkPageRippleService _ripple;
  final List<_EInkPageEntry> _entries = <_EInkPageEntry>[];
  StreamSubscription<HardwarePageKeyDirection>? _subscription;
  DateTime? _lastKeyAt;
  bool _hardwareKeysEnabled = false;
  bool? _lastNativeEnabled;

  void _ensureSubscribed() {
    _subscription ??= _keys.directions.listen(_onDirection);
  }

  void setHardwareKeysEnabled(bool enabled) {
    if (_hardwareKeysEnabled == enabled) {
      return;
    }
    _hardwareKeysEnabled = enabled;
    if (enabled) {
      // 只有用户打开开关才接触宿主通道；默认关闭时不订阅方向也不发消息。
      _ensureSubscribed();
    }
    _syncNative();
  }

  void register(
    Object token,
    EInkPageHandler handler, {
    bool isVisible = true,
  }) {
    _entries.removeWhere((entry) => identical(entry.token, token));
    _entries.add(
      _EInkPageEntry(token: token, handler: handler, isVisible: isVisible),
    );
    _syncNative();
  }

  void setVisible(Object token, bool isVisible) {
    final index = _entries.indexWhere((entry) => identical(entry.token, token));
    if (index < 0 || _entries[index].isVisible == isVisible) {
      return;
    }
    _entries[index].isVisible = isVisible;
    _syncNative();
  }

  void unregister(Object token) {
    final before = _entries.length;
    _entries.removeWhere((entry) => identical(entry.token, token));
    if (_entries.length != before) {
      _syncNative();
    }
  }

  EInkPageHandler? get _activeHandler {
    for (var index = _entries.length - 1; index >= 0; index--) {
      if (_entries[index].isVisible) {
        return _entries[index].handler;
      }
    }
    return null;
  }

  /// 文本输入聚焦时实体翻页键让位给光标移动与输入法。
  bool get _isTextInputFocused {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null || !focusContext.mounted) {
      return false;
    }
    if (focusContext.widget is EditableText) {
      return true;
    }
    return focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  void _onDirection(HardwarePageKeyDirection direction) {
    if (!_hardwareKeysEnabled || _isTextInputFocused) {
      return;
    }
    final handler = _activeHandler;
    if (handler == null) {
      return;
    }
    final now = DateTime.now();
    final last = _lastKeyAt;
    if (last != null && now.difference(last) < _keyDebounce) {
      return;
    }
    _lastKeyAt = now;
    if (direction == HardwarePageKeyDirection.previous) {
      handler.pageUp();
    } else {
      handler.pageDown();
    }
  }

  void _syncNative() {
    if (!_hardwareKeysEnabled) {
      if (_lastNativeEnabled == true) {
        _lastNativeEnabled = false;
        unawaited(_keys.setEnabled(false));
      }
      return;
    }
    _ensureSubscribed();
    final enabled = _activeHandler != null;
    if (_lastNativeEnabled == enabled) {
      return;
    }
    if (!enabled && _lastNativeEnabled != true) {
      return;
    }
    _lastNativeEnabled = enabled;
    unawaited(_keys.setEnabled(enabled));
  }

  /// 为滚动列表创建步进目标；角标、边缘点击与实体键共用同一实现。
  EInkScrollPageHandler createScrollHandler(
    ScrollController controller, {
    EInkScrollPageBoundaryDelegate? boundaryDelegate,
    EInkScrollStepResolver? stepResolver,
  }) {
    return EInkScrollPageHandler(
      controller,
      ripple: _ripple,
      boundaryDelegate: boundaryDelegate,
      stepResolver: stepResolver,
    );
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    _entries.clear();
  }
}

/// 基于滚动控制器的步进目标：默认每次移动 85% 视口，支持可选步长规划与跨页委托。
class EInkScrollPageHandler extends ChangeNotifier implements EInkPageHandler {
  EInkScrollPageHandler(
    ScrollController controller, {
    required this.ripple,
    this.viewportFraction = 0.85,
    EInkScrollPageBoundaryDelegate? boundaryDelegate,
    EInkScrollStepResolver? stepResolver,
  }) : _controller = controller,
       _boundaryDelegate = boundaryDelegate,
       _stepResolver = stepResolver {
    _controller.addListener(_syncBounds);
    _syncBounds(notify: false);
  }

  ScrollController _controller;
  final EInkPageRippleService ripple;
  final double viewportFraction;
  EInkScrollPageBoundaryDelegate? _boundaryDelegate;
  EInkScrollStepResolver? _stepResolver;
  bool _canScrollUp = false;
  bool _canScrollDown = false;
  bool _canPageUp = false;
  bool _canPageDown = false;
  EInkCornerUpAction _upActionKind = EInkCornerUpAction.pageUp;
  EInkCornerDownAction _downActionKind = EInkCornerDownAction.pageDown;
  bool _disposed = false;
  int _jumpToken = 0;

  ScrollController get controller => _controller;

  set controller(ScrollController controller) {
    if (identical(_controller, controller)) {
      return;
    }
    _jumpToken++;
    _controller.removeListener(_syncBounds);
    _controller = controller;
    _controller.addListener(_syncBounds);
    _syncBounds();
  }

  set boundaryDelegate(EInkScrollPageBoundaryDelegate? value) {
    if (identical(_boundaryDelegate, value)) return;
    _boundaryDelegate = value;
    _syncBounds();
  }

  set stepResolver(EInkScrollStepResolver? value) {
    if (identical(_stepResolver, value)) return;
    _stepResolver = value;
  }

  /// 当前页内是否还能向上滚动（不含跨上一页；用于放行页顶下拉刷新）。
  bool get canScrollUp => _canScrollUp;

  @override
  bool get canPageUp => _canPageUp;

  @override
  bool get canPageDown => _canPageDown;

  EInkCornerUpAction get upActionKind => _upActionKind;

  EInkCornerDownAction get downActionKind => _downActionKind;

  @override
  void pageUp() {
    if (!_disposed) {
      unawaited(_performStep(-1));
    }
  }

  @override
  void pageDown() {
    if (!_disposed) {
      unawaited(_performStep(1));
    }
  }

  /// 长按“上”键：未在页顶时直接回当前页页顶；已在页顶且存在上一页时跳到上一页。
  void pageTopOrPrevious() {
    if (!_disposed) {
      unawaited(_performTopOrPrevious());
    }
  }

  void refreshBounds() => _syncBounds();

  void _syncBounds({bool notify = true}) {
    if (_disposed) {
      return;
    }
    final bounds = _readBounds();
    final delegate = _boundaryDelegate;
    final loading = delegate?.isLoadingPage ?? false;
    final nextCanUp =
        !loading &&
        (bounds.canUp || (delegate != null && delegate.hasPreviousPage));
    final nextCanDown =
        !loading &&
        (bounds.canDown ||
            (delegate != null &&
                (delegate.hasNextPage ||
                    delegate.tailPending ||
                    delegate.atThreadEnd)));
    final nextUpAction = !bounds.canUp && (delegate?.hasPreviousPage ?? false)
        ? EInkCornerUpAction.previousPage
        : EInkCornerUpAction.pageUp;
    final nextDownAction = bounds.canDown
        ? EInkCornerDownAction.pageDown
        : (delegate?.hasNextPage ?? false)
        ? EInkCornerDownAction.nextPage
        : (delegate?.atThreadEnd ?? false)
        ? EInkCornerDownAction.firstPost
        : EInkCornerDownAction.pageDown;

    if (bounds.canUp == _canScrollUp &&
        bounds.canDown == _canScrollDown &&
        nextCanUp == _canPageUp &&
        nextCanDown == _canPageDown &&
        nextUpAction == _upActionKind &&
        nextDownAction == _downActionKind) {
      return;
    }
    _canScrollUp = bounds.canUp;
    _canScrollDown = bounds.canDown;
    _canPageUp = nextCanUp;
    _canPageDown = nextCanDown;
    _upActionKind = nextUpAction;
    _downActionKind = nextDownAction;
    if (notify) {
      notifyListeners();
    }
  }

  ({bool canUp, bool canDown}) _readBounds() {
    if (_controller.positions.length != 1) {
      return (canUp: false, canDown: false);
    }
    final position = _controller.position;
    if (!position.hasContentDimensions) {
      return (canUp: false, canDown: false);
    }
    return (
      canUp: position.pixels > position.minScrollExtent + 1.0,
      canDown: position.pixels < position.maxScrollExtent - 1.0,
    );
  }

  Future<void> _performTopOrPrevious() async {
    if (_disposed || _controller.positions.length != 1) {
      return;
    }
    final delegate = _boundaryDelegate;
    if (delegate?.isLoadingPage == true) {
      return;
    }
    final position = _controller.position;
    if (!position.hasContentDimensions) {
      return;
    }
    if (position.pixels <= position.minScrollExtent + 1.0) {
      if (delegate != null && delegate.hasPreviousPage) {
        await ripple.triggerPageRippleBounded(
          forward: false,
          speed: EInkRippleSpeed.standard,
        );
        if (!_disposed) {
          await delegate.onPreviousPage();
        }
      }
      return;
    }
    final token = ++_jumpToken;
    final controller = _controller;
    await ripple.triggerPageRippleBounded(
      forward: false,
      speed: EInkRippleSpeed.standard,
    );
    if (_disposed ||
        token != _jumpToken ||
        !identical(_controller, controller) ||
        controller.positions.length != 1) {
      return;
    }
    final latest = controller.position;
    if (!latest.hasContentDimensions) return;
    if ((latest.pixels - latest.minScrollExtent).abs() > 0.5) {
      controller.jumpTo(latest.minScrollExtent);
    }
  }

  Future<void> _performStep(int direction) async {
    if (_disposed || _controller.positions.length != 1) {
      return;
    }
    final delegate = _boundaryDelegate;
    if (delegate?.isLoadingPage == true) {
      return;
    }
    final position = _controller.position;
    if (!position.hasContentDimensions || !position.hasViewportDimension) {
      return;
    }
    final forward = direction > 0;
    final atBoundary = forward
        ? position.pixels >= position.maxScrollExtent - 1.0
        : position.pixels <= position.minScrollExtent + 1.0;

    if (atBoundary) {
      if (delegate == null) {
        return;
      }
      if (forward) {
        if (delegate.hasNextPage) {
          await ripple.triggerPageRippleBounded(
            forward: true,
            speed: EInkRippleSpeed.standard,
          );
          if (!_disposed) await delegate.onNextPage();
        } else if (delegate.tailPending) {
          delegate.onTailPending();
        } else if (delegate.atThreadEnd) {
          await ripple.triggerPageRippleBounded(
            forward: true,
            speed: EInkRippleSpeed.standard,
          );
          if (!_disposed) await delegate.onReturnToFirstPost();
        }
      } else if (delegate.hasPreviousPage) {
        await ripple.triggerPageRippleBounded(
          forward: false,
          speed: EInkRippleSpeed.standard,
        );
        if (!_disposed) await delegate.onPreviousPage();
      }
      return;
    }

    final viewport = position.viewportDimension;
    if (!viewport.isFinite || viewport <= 0) {
      return;
    }
    final step = (viewport * viewportFraction).clamp(120.0, viewport);
    final planned = _stepResolver?.call(position: position, forward: forward);
    final rawTarget = planned ?? (position.pixels + direction * step);
    final target = rawTarget
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if ((target - position.pixels).abs() < 0.5) {
      return;
    }
    final token = ++_jumpToken;
    final controller = _controller;
    await ripple.triggerPageRippleBounded(
      forward: forward,
      speed: EInkRippleSpeed.standard,
    );
    if (_disposed ||
        token != _jumpToken ||
        !identical(_controller, controller) ||
        controller.positions.length != 1) {
      return;
    }
    final latestPosition = controller.position;
    if (!latestPosition.hasContentDimensions ||
        !latestPosition.hasViewportDimension) {
      return;
    }
    final clampedTarget = target
        .clamp(latestPosition.minScrollExtent, latestPosition.maxScrollExtent)
        .toDouble();
    if ((clampedTarget - latestPosition.pixels).abs() < 0.5) {
      return;
    }
    controller.jumpTo(clampedTarget);
  }

  @override
  void dispose() {
    _disposed = true;
    _jumpToken++;
    _controller.removeListener(_syncBounds);
    super.dispose();
  }
}

final eInkPagingRouterProvider = Provider<EInkPagingRouter>((ref) {
  final router = EInkPagingRouter(
    ref.watch(einkHardwarePageKeysServiceProvider),
    ref.watch(einkPageRippleServiceProvider),
  );
  ref.onDispose(router.dispose);
  return router;
});
