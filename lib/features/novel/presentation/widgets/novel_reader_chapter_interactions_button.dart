import 'package:flutter/material.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_loading_indicator.dart';

class NovelReaderChapterInteractionsButton extends StatelessWidget {
  const NovelReaderChapterInteractionsButton({
    super.key,
    required this.visible,
    required this.busy,
    required this.onPressed,
    required this.backgroundColor,
    required this.foregroundColor,
    this.onPointerDown,
    this.surfaceKey = const Key('novel-reader-chapter-interactions-button'),
    this.elevation = 2,
  });

  final bool visible;
  final bool busy;
  final VoidCallback onPressed;
  final VoidCallback? onPointerDown;
  final Color backgroundColor;
  final Color foregroundColor;
  final Key surfaceKey;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final eInk = EInkModeScope.of(context);
    final label = busy
        ? l10n.novelOpeningChapterInteractions
        : l10n.novelViewChapterInteractionsSemantics;
    final duration = MediaQuery.disableAnimationsOf(context) || eInk
        ? Duration.zero
        : const Duration(milliseconds: 160);
    final resolvedBackground = eInk
        ? backgroundColor
        : backgroundColor.withValues(alpha: highContrast ? 0.82 : 0.5);
    final resolvedForeground = eInk
        ? foregroundColor
        : foregroundColor.withValues(alpha: highContrast ? 1 : 0.5);
    final resolvedProgressColor = eInk
        ? foregroundColor
        : foregroundColor.withValues(alpha: highContrast ? 1 : 0.72);
    return AnimatedSwitcher(
      duration: duration,
      child: !visible
          ? const SizedBox.shrink(
              key: Key('novel-reader-chapter-interactions-hidden'),
            )
          : Listener(
              key: surfaceKey,
              onPointerDown: (_) => onPointerDown?.call(),
              child: Semantics(
                button: true,
                enabled: !busy,
                label: label,
                child: Tooltip(
                  message: label,
                  triggerMode: TooltipTriggerMode.manual,
                  excludeFromSemantics: true,
                  child: Material(
                    color: resolvedBackground,
                    elevation: eInk ? 0 : elevation,
                    animationDuration: Duration.zero,
                    shadowColor: eInk
                        ? Colors.transparent
                        : Colors.black.withValues(alpha: 0.18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: eInk
                          ? BorderSide(
                              color: AppTheme.eInkBorderColor(
                                ThemeData.estimateBrightnessForColor(
                                  backgroundColor,
                                ),
                              ),
                            )
                          : BorderSide.none,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: busy ? null : onPressed,
                      child: SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: busy
                              ? SizedBox.square(
                                  dimension: 18,
                                  child: AppProgressSpinner(
                                    strokeWidth: 2,
                                    color: resolvedProgressColor,
                                    fallback: Icon(
                                      Icons.hourglass_empty,
                                      size: 18,
                                      color: resolvedProgressColor,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.rate_review_outlined,
                                  size: 24,
                                  color: resolvedForeground,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
