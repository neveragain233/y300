import 'package:flutter/material.dart';
import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/l10n/app_localizations.dart';

/// 墨水屏与减少动态效果感知的环形加载指示器。
///
/// 传入确定进度 [value] 时静态展示进度；不确定加载在墨水屏或减少动态效果下
/// 替换为 [fallback]（默认空占位），避免电泳屏 60fps 持续刷新。
class AppProgressSpinner extends StatelessWidget {
  const AppProgressSpinner({
    super.key,
    this.value,
    this.strokeWidth = 4.0,
    this.color,
    this.backgroundColor,
    this.semanticsLabel,
    this.semanticsValue,
    this.fallback,
  });

  final double? value;
  final double strokeWidth;
  final Color? color;
  final Color? backgroundColor;
  final String? semanticsLabel;
  final String? semanticsValue;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    if (value == null && AppMotion.reduceMotion(context)) {
      return fallback ?? const SizedBox.shrink();
    }
    return CircularProgressIndicator(
      value: value,
      strokeWidth: strokeWidth,
      color: color,
      backgroundColor: backgroundColor,
      semanticsLabel: semanticsLabel,
      semanticsValue: semanticsValue,
    );
  }
}

/// 墨水屏与减少动态效果感知的线性进度条。
///
/// 传入确定进度 [value] 时静态展示；不确定进度在墨水屏或减少动态效果下隐藏，
/// 避免顶部/行内进度条持续循环滑动。
class AppLinearLoadingBar extends StatelessWidget {
  const AppLinearLoadingBar({
    super.key,
    this.value,
    this.minHeight,
    this.color,
    this.backgroundColor,
    this.valueColor,
    this.borderRadius,
    this.semanticsLabel,
    this.semanticsValue,
  });

  final double? value;
  final double? minHeight;
  final Color? color;
  final Color? backgroundColor;
  final Animation<Color?>? valueColor;
  final BorderRadiusGeometry? borderRadius;
  final String? semanticsLabel;
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    if (value == null && AppMotion.reduceMotion(context)) {
      return const SizedBox.shrink();
    }
    return LinearProgressIndicator(
      value: value,
      minHeight: minHeight,
      color: color,
      backgroundColor: backgroundColor,
      valueColor: valueColor,
      borderRadius: borderRadius,
      semanticsLabel: semanticsLabel,
      semanticsValue: semanticsValue,
    );
  }
}

/// 居中加载视图：普通模式显示环形指示器，墨水屏模式显示静态文字说明。
class AppCenteredLoadingView extends StatelessWidget {
  const AppCenteredLoadingView({
    super.key,
    this.label,
    this.strokeWidth = 4.0,
    this.color,
  });

  final String? label;
  final double strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduceMotion(context)) {
      final theme = Theme.of(context);
      final text = label ?? AppLocalizations.of(context).commonLoading;
      return Center(
        child: Semantics(
          liveRegion: true,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: color ?? theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    return Center(
      child: CircularProgressIndicator(strokeWidth: strokeWidth, color: color),
    );
  }
}

/// 墨水屏感知的下拉刷新外壳：墨水屏下保留下拉触发手势，关闭顶部旋转圆环。
class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.color,
    this.backgroundColor,
    this.displacement = 40.0,
    this.edgeOffset = 0.0,
    this.elevation = 2.0,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    this.triggerMode = RefreshIndicatorTriggerMode.onEdge,
    this.semanticsLabel,
    this.semanticsValue,
  });

  final RefreshCallback onRefresh;
  final Widget child;
  final Color? color;
  final Color? backgroundColor;
  final double displacement;
  final double edgeOffset;
  final double elevation;
  final ScrollNotificationPredicate notificationPredicate;
  final RefreshIndicatorTriggerMode triggerMode;
  final String? semanticsLabel;
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduceMotion(context)) {
      return RefreshIndicator.noSpinner(
        onRefresh: onRefresh,
        elevation: elevation,
        notificationPredicate: notificationPredicate,
        triggerMode: triggerMode,
        semanticsLabel: semanticsLabel,
        semanticsValue: semanticsValue,
        child: child,
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: color,
      backgroundColor: backgroundColor,
      displacement: displacement,
      edgeOffset: edgeOffset,
      elevation: elevation,
      notificationPredicate: notificationPredicate,
      triggerMode: triggerMode,
      semanticsLabel: semanticsLabel,
      semanticsValue: semanticsValue,
      child: child,
    );
  }
}
