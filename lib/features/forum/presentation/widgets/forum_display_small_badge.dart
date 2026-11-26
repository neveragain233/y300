import 'package:flutter/material.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/forum/presentation/widgets/forum_display_theme.dart';

/// 版块列表的紧凑数字/标签徽章。
class ForumDisplaySmallBadge extends StatelessWidget {
  const ForumDisplaySmallBadge({
    super.key,
    required this.label,
    required this.accentColor,
    required this.palette,
  });

  final String label;
  final Color accentColor;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final eInk = EInkModeScope.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: eInk
            ? palette.surfaceContainerLow
            : palette.surfaceContainerHigh.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(8),
        border: eInk ? Border.all(color: palette.outlineSoft) : null,
        boxShadow: eInk
            ? null
            : [
                BoxShadow(
                  color: palette.stateLayer.withValues(alpha: 0.045),
                  blurRadius: 5,
                  offset: const Offset(0, 1.5),
                ),
              ],
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 26, minHeight: 18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: accentColor,
                height: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
