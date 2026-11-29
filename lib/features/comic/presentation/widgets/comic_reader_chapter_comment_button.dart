import 'package:flutter/material.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/l10n/app_localizations.dart';

/// 漫画阅读器章尾评论悬浮按钮，视觉与交互规范对齐小说章末互动按钮。
class ComicReaderChapterCommentButton extends StatelessWidget {
  const ComicReaderChapterCommentButton({
    super.key,
    required this.visible,
    required this.onPressed,
    required this.backgroundColor,
    required this.foregroundColor,
    this.onPointerDown,
    this.surfaceKey = const Key('comic-reader-chapter-comment-button'),
    this.elevation = 2,
  });

  final bool visible;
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
    final label = l10n.comicChapterCommentDockSemantics;
    final duration = MediaQuery.disableAnimationsOf(context) || eInk
        ? Duration.zero
        : const Duration(milliseconds: 160);
    final resolvedBackground = eInk
        ? backgroundColor
        : backgroundColor.withValues(alpha: highContrast ? 0.82 : 0.5);
    final resolvedForeground = eInk
        ? foregroundColor
        : foregroundColor.withValues(alpha: highContrast ? 1 : 0.5);
    return AnimatedSwitcher(
      duration: duration,
      child: !visible
          ? const SizedBox.shrink(
              key: Key('comic-reader-chapter-comment-hidden'),
            )
          : Listener(
              key: surfaceKey,
              onPointerDown: (_) => onPointerDown?.call(),
              child: Semantics(
                button: true,
                enabled: true,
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
                      onTap: onPressed,
                      child: SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: Icon(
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
