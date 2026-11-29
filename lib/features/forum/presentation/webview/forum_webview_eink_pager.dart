import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/app/settings/eink_mode.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/core/eink/eink_page_ripple.dart';
import 'package:y300/core/eink/eink_paging_router.dart';
import 'package:y300/features/forum/presentation/webview/forum_webview_driver.dart';

/// 墨水屏模式下为内置网页提供实体翻页键与右下角翻页按钮。
///
/// 通过 JS `window.scrollBy` / `window.scrollTo` 驱动网页滚动，不包裹外层
/// Flutter Scrollable，避免与平台视图垂直手势冲突。
class ForumWebViewEInkPager extends ConsumerStatefulWidget {
  const ForumWebViewEInkPager({
    super.key,
    required this.driver,
    required this.child,
  });

  final ForumWebViewDriver driver;
  final Widget child;

  @override
  ConsumerState<ForumWebViewEInkPager> createState() =>
      _ForumWebViewEInkPagerState();
}

class _ForumWebViewEInkPagerState extends ConsumerState<ForumWebViewEInkPager>
    implements EInkPageHandler {
  EInkPagingRouter? _router;
  bool _active = false;
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMode();
  }

  void _syncMode() {
    final enabled = EInkModeScope.of(context);
    if (enabled == _active) {
      if (_active) _updateVisibility();
      return;
    }
    if (enabled) {
      _active = true;
      _visible = _computeVisible();
      final router = ref.read(eInkPagingRouterProvider);
      _router = router;
      router.register(this, this, isVisible: _visible);
    } else {
      _deactivate();
    }
  }

  bool _computeVisible() {
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    return TickerMode.valuesOf(context).enabled;
  }

  void _updateVisibility() {
    final visible = _computeVisible();
    if (visible == _visible) return;
    _visible = visible;
    _router?.setVisible(this, visible);
  }

  void _deactivate() {
    _router?.unregister(this);
    _router = null;
    _active = false;
    _visible = false;
  }

  @override
  void dispose() {
    _router?.unregister(this);
    _router = null;
    super.dispose();
  }

  @override
  bool get canPageUp => true;

  @override
  bool get canPageDown => true;

  @override
  void pageUp() => unawaited(_scrollBy(forward: false));

  @override
  void pageDown() => unawaited(_scrollBy(forward: true));

  void _scrollToTop() => unawaited(_scrollTop());

  Future<void> _scrollBy({required bool forward}) async {
    if (!mounted || !_active) return;
    await ref
        .read(einkPageRippleServiceProvider)
        .triggerPageRippleBounded(forward: forward);
    if (!mounted || !_active) return;
    final sign = forward ? '' : '-';
    try {
      await widget.driver.runJavaScriptReturningResult(
        'window.scrollBy(0, ${sign}Math.max(120, Math.round(window.innerHeight * 0.85)));',
      );
    } catch (_) {}
  }

  Future<void> _scrollTop() async {
    if (!mounted || !_active) return;
    await ref
        .read(einkPageRippleServiceProvider)
        .triggerPageRippleBounded(forward: false);
    if (!mounted || !_active) return;
    try {
      await widget.driver.runJavaScriptReturningResult(
        'window.scrollTo(0, 0);',
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (!_active) {
      return widget.child;
    }
    final showCornerButtons = ref.watch(eInkCornerButtonsProvider);
    if (!showCornerButtons) {
      return widget.child;
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        PositionedDirectional(
          end: 0,
          bottom: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(right: 12, bottom: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _WebViewCornerButton(
                    key: const Key('eink-webview-page-up'),
                    icon: Icons.keyboard_arrow_up,
                    isDark: isDark,
                    onTap: pageUp,
                    onLongPress: _scrollToTop,
                  ),
                  _WebViewCornerButton(
                    key: const Key('eink-webview-page-down'),
                    icon: Icons.keyboard_arrow_down,
                    isDark: isDark,
                    onTap: pageDown,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WebViewCornerButton extends StatelessWidget {
  const _WebViewCornerButton({
    super.key,
    required this.icon,
    required this.isDark,
    required this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final background = isDark
        ? const Color(0xFF141414)
        : const Color(0xFFFFFFFF);
    final border = isDark ? const Color(0xFF555555) : const Color(0xFFCCCCCC);
    final foreground = isDark
        ? const Color(0xFFEAEAEA)
        : const Color(0xFF222222);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: border),
            ),
            child: Icon(icon, size: 22, color: foreground),
          ),
        ),
      ),
    );
  }
}
