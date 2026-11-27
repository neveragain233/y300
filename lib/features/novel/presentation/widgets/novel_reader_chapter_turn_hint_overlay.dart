import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/novel/presentation/models/novel_reader_chapter_turn.dart';
import 'package:y300/features/novel/presentation/novel_text_resolver.dart';
import 'package:y300/l10n/app_localizations.dart';

class NovelReaderChapterTurnHintOverlay extends StatelessWidget {
  const NovelReaderChapterTurnHintOverlay({
    super.key,
    required this.hint,
    required this.bottomInset,
  });

  final ValueListenable<NovelReaderChapterTurnHint?> hint;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eInk = EInkModeScope.of(context);
    return Positioned(
      left: 0,
      right: 0,
      bottom: bottomInset + NovelReaderChapterTurnHintLayout.bottomInset,
      child: ValueListenableBuilder<NovelReaderChapterTurnHint?>(
        valueListenable: hint,
        builder: (context, value, _) {
          if (value == null) {
            return const SizedBox.shrink();
          }
          return Center(
            child: DecoratedBox(
              key: const Key('novel-reader-chapter-turn-hint'),
              decoration: BoxDecoration(
                color: eInk
                    ? theme.colorScheme.surface
                    : theme.colorScheme.surfaceContainerHighest.withValues(
                        alpha:
                            NovelReaderChapterTurnHintLayout.backgroundOpacity,
                      ),
                border: eInk
                    ? Border.all(
                        color: AppTheme.eInkBorderColor(theme.brightness),
                      )
                    : null,
                borderRadius: const BorderRadius.all(
                  Radius.circular(
                    NovelReaderChapterTurnHintLayout.cornerRadius,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal:
                      NovelReaderChapterTurnHintLayout.horizontalPadding,
                  vertical: NovelReaderChapterTurnHintLayout.verticalPadding,
                ),
                child: Text(
                  NovelTextResolver.chapterTurnHint(
                    AppLocalizations.of(context),
                    value,
                  ),
                  key: const Key('novel-reader-chapter-turn-hint-text'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: eInk
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
