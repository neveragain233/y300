import 'package:flutter/material.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/novel/presentation/services/novel_reader_pagination_measure_adapter.dart';
import 'package:y300/l10n/app_localizations.dart';

/// 横向分页等待或停滞时的提示条。
///
/// 墨水屏模式下禁用抬升阴影并使用高对比实色描边，避免灰阶刷新残影。
class NovelReaderPaginationPauseNotice extends StatelessWidget {
  const NovelReaderPaginationPauseNotice({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final eInk = EInkModeScope.of(context);
    final message = switch (error) {
      null => l10n.novelPagedWaitingForPage,
      NovelReaderPaginationException(code: 'backgroundPaginationIdle') =>
        l10n.novelPagedBackgroundPaused,
      NovelReaderPaginationException(code: 'targetPageWaitExceeded') =>
        l10n.novelPagedWaitTimedOut,
      _ => l10n.novelPagedLayoutFailed,
    };
    return Material(
      key: const Key('novel-reader-pagination-paused'),
      elevation: eInk ? 0 : 2,
      shadowColor: eInk ? Colors.transparent : null,
      color: eInk ? scheme.surface : scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: eInk
            ? BorderSide(color: AppTheme.eInkBorderColor(scheme.brightness))
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            if (onRetry != null)
              TextButton(
                key: const Key('novel-reader-pagination-retry'),
                onPressed: onRetry,
                child: Text(l10n.commonRetry),
              ),
          ],
        ),
      ),
    );
  }
}
