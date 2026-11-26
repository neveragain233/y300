import 'package:flutter/material.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/app/theme/app_theme_semantics.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/l10n/app_localizations.dart';

/// A quiet return action that leaves the underlying conversation visible.
class ConversationLatestButton extends StatelessWidget {
  const ConversationLatestButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.y300NativeContent;
    final eInk = EInkModeScope.of(context);
    return IconButton(
      tooltip: AppLocalizations.of(context).messageLatest,
      onPressed: onPressed,
      icon: const Icon(Icons.keyboard_double_arrow_down_rounded, size: 22),
      style: IconButton.styleFrom(
        // Only the surface fades; the arrow stays legible over message bubbles.
        backgroundColor: eInk
            ? theme.colorScheme.surface
            : palette.card.withValues(alpha: 0.35),
        foregroundColor: palette.body,
        overlayColor: palette.subtleStateLayer,
        side: eInk
            ? BorderSide(color: AppTheme.eInkBorderColor(theme.brightness))
            : BorderSide.none,
        elevation: eInk ? 0 : 2,
        shadowColor: eInk
            ? Colors.transparent
            : theme.colorScheme.shadow.withValues(alpha: 0.16),
        surfaceTintColor: Colors.transparent,
        shape: const CircleBorder(),
        fixedSize: const Size.square(40),
        minimumSize: const Size.square(40),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
