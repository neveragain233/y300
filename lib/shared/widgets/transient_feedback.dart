import 'package:flutter/material.dart';
import 'package:prism_ui/liquid_glass.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/shared/widgets/app_glass_surface.dart';
import 'package:y300/shared/widgets/app_prism_theme.dart';

const Duration kTransientSnackBarDuration = Duration(seconds: 3);
const Duration kTransientSnackBarActionDuration = Duration(seconds: 4);
const AnimationStyle kTransientSnackBarAnimationStyle = AnimationStyle(
  duration: Duration(milliseconds: 280),
  reverseDuration: Duration(milliseconds: 220),
);

/// Returns an explicit animation style for SnackBars.
///
/// Always returns a non-null [AnimationStyle] because Flutter's
/// `ScaffoldMessengerState` only updates its controller durations when a
/// non-null style is passed; returning `null` after showing an e-ink toast
/// would leave `_snackBarController` stuck at `Duration.zero`.
AnimationStyle transientSnackBarAnimationStyle(BuildContext context) {
  return AppMotion.reduceMotion(context)
      ? AnimationStyle.noAnimation
      : kTransientSnackBarAnimationStyle;
}

/// Captures themed SnackBar styling before async gaps or overlay actions.
@immutable
final class TransientFeedbackStyle {
  const TransientFeedbackStyle({
    required this.backgroundColor,
    this.glass = false,
    required this.textStyle,
    required this.detailTextStyle,
    required this.actionTextColor,
    required this.elevation,
    required this.shape,
    required this.animationStyle,
  });

  factory TransientFeedbackStyle.capture(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final eInk = EInkModeScope.of(context);
    final background = eInk
        ? scheme.surface
        : scheme.brightness == Brightness.dark
        ? scheme.surfaceContainerHigh
        : scheme.surfaceContainerLowest;
    final borderColor = eInk
        ? AppTheme.eInkBorderColor(scheme.brightness)
        : scheme.outlineVariant.withValues(alpha: 0.6);
    return TransientFeedbackStyle(
      backgroundColor: background,
      glass:
          !eInk &&
          !MediaQuery.highContrastOf(context) &&
          LiquidGlassScope.of(context),
      textStyle: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
      detailTextStyle: theme.textTheme.bodySmall?.copyWith(
        color: eInk ? scheme.onSurface : scheme.onSurfaceVariant,
      ),
      actionTextColor: eInk ? scheme.onSurface : scheme.primary,
      elevation: eInk ? 0 : 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: borderColor, width: 1),
      ),
      animationStyle: transientSnackBarAnimationStyle(context),
    );
  }

  final bool glass;
  final Color backgroundColor;
  final TextStyle? textStyle;
  final TextStyle? detailTextStyle;
  final Color actionTextColor;
  final double elevation;
  final ShapeBorder shape;
  final AnimationStyle animationStyle;

  SnackBar buildSnackBar(
    String message, {
    String? detail,
    SnackBarAction? action,
    Key? snackBarKey,
    VoidCallback? onVisible,
    Widget Function(Widget)? contentWrapper,
    Duration? duration,
    EdgeInsetsGeometry? margin,
    double actionOverflowThreshold = 0.25,
  }) {
    final trimmedDetail = detail?.trim();
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message.trim(), style: textStyle),
        if (trimmedDetail != null && trimmedDetail.isNotEmpty)
          Text(trimmedDetail, style: detailTextStyle),
      ],
    );
    final button = action == null
        ? null
        : SnackBarAction(
            key: action.key,
            label: action.label,
            onPressed: action.onPressed,
            textColor: action.textColor ?? actionTextColor,
            disabledTextColor: action.disabledTextColor,
            backgroundColor: action.backgroundColor ?? Colors.transparent,
            disabledBackgroundColor: action.disabledBackgroundColor,
          );
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: button == null
          ? text
          : LayoutBuilder(
              builder: (context, constraints) {
                final label = TextPainter(
                  text: TextSpan(
                    text: button.label,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                )..layout();
                final stack =
                    label.width + 16 >
                    constraints.maxWidth * actionOverflowThreshold;
                label.dispose();
                return stack
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          text,
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: button,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: text),
                          button,
                        ],
                      );
              },
            ),
    );
    return SnackBar(
      key: snackBarKey,
      onVisible: onVisible,
      content: Builder(
        builder: (context) {
          final scheme = Theme.of(context).colorScheme;
          final child = ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: body,
            ),
          );
          final surface =
              glass &&
                  LiquidGlassScope.of(context) &&
                  !MediaQuery.highContrastOf(context) &&
                  !EInkModeScope.of(context)
              ? LiquidGlass(
                  style: LiquidGlassStyle.banner(prismColorSchemeOf(scheme)),
                  borderRadius: BorderRadius.circular(26),
                  shadows: AppGlassSurface.shadowsOf(scheme, eInk: false),
                  child: Material(
                    type: MaterialType.transparency,
                    child: child,
                  ),
                )
              : Material(color: backgroundColor, shape: shape, child: child);
          return contentWrapper?.call(surface) ?? surface;
        },
      ),
      behavior: margin != null ? SnackBarBehavior.floating : null,
      margin: margin,
      dismissDirection: DismissDirection.down,
      duration:
          duration ??
          (action != null
              ? kTransientSnackBarActionDuration
              : kTransientSnackBarDuration),
      persist: false,
      showCloseIcon: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(26)),
      ),
    );
  }
}

/// 构造与页面表面协调的短时提示。
///
/// `ScaffoldMessenger` 位于应用根玻璃宿主之外，SnackBar 读不到
/// `LiquidGlassScope` 的采样输入，因此这里保留原 SnackBar 端口，改用与页面
/// 分组一致的实色表面、圆角、描边和文字层级，避免反向色块与浅色页面脱节。
/// 队列、时限、撤销动作、遮挡避让和 key 仍沿用原实现。
SnackBar buildTransientSnackBar(
  BuildContext context,
  String message, {
  String? detail,
  SnackBarAction? action,
  Key? snackBarKey,
  Duration? duration,
  EdgeInsetsGeometry? margin,
  double actionOverflowThreshold = 0.25,
}) {
  return TransientFeedbackStyle.capture(context).buildSnackBar(
    message,
    detail: detail,
    action: action,
    snackBarKey: snackBarKey,
    duration: duration,
    margin: margin,
    actionOverflowThreshold: actionOverflowThreshold,
  );
}

/// Shows short-lived user feedback without adding a persistent layout region.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason>?
showTransientSnackBar(
  BuildContext context,
  String message, {
  String? detail,
  SnackBarAction? action,
  Key? snackBarKey,
  Duration? duration,
  EdgeInsetsGeometry? margin,
  double actionOverflowThreshold = 0.25,
  bool replaceCurrent = true,
}) {
  return showTransientSnackBarWithMessenger(
    ScaffoldMessenger.maybeOf(context),
    TransientFeedbackStyle.capture(context),
    message,
    detail: detail,
    action: action,
    snackBarKey: snackBarKey,
    duration: duration,
    margin: margin,
    actionOverflowThreshold: actionOverflowThreshold,
    replaceCurrent: replaceCurrent,
  );
}

/// Shows short-lived user feedback using a pre-captured messenger and style.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason>?
showTransientSnackBarWithMessenger(
  ScaffoldMessengerState? messenger,
  TransientFeedbackStyle style,
  String message, {
  String? detail,
  SnackBarAction? action,
  Key? snackBarKey,
  Duration? duration,
  EdgeInsetsGeometry? margin,
  double actionOverflowThreshold = 0.25,
  bool replaceCurrent = true,
}) {
  final trimmed = message.trim();
  if (trimmed.isEmpty || messenger == null || !messenger.mounted) {
    return null;
  }
  if (replaceCurrent) {
    messenger.hideCurrentSnackBar();
  }
  return messenger.showSnackBar(
    style.buildSnackBar(
      trimmed,
      detail: detail,
      action: action,
      snackBarKey: snackBarKey,
      duration: duration,
      margin: margin,
      actionOverflowThreshold: actionOverflowThreshold,
    ),
    snackBarAnimationStyle: style.animationStyle,
  );
}
