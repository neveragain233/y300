import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/features/comic/data/providers/comic_download_queue_providers.dart';
import 'package:y300/features/comic/domain/models/comic_download_queue_models.dart';
import 'package:y300/features/comic/domain/services/comic_download_queue.dart';
import 'package:y300/features/comic/domain/services/comic_progressive_download_policy.dart';
import 'package:y300/features/comic/presentation/comic_text_resolver.dart';
import 'package:y300/features/library_shared/presentation/services/library_error_summary.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_grouped_list.dart';
import 'package:y300/shared/widgets/app_loading_indicator.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
import 'package:y300/shared/widgets/app_select_menu.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';

class ComicDownloadQueuePage extends ConsumerWidget {
  const ComicDownloadQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final queue = ref.watch(comicDownloadQueueProvider);
    final snapshot = ref.watch(comicDownloadQueueSnapshotProvider);
    return Scaffold(
      appBar: AppPageAppBar(title: l10n.comicDownloadQueue),
      body: ValueListenableBuilder<ComicDownloadQueueSnapshot>(
        valueListenable: snapshot,
        builder: (context, value, _) {
          final active = value.activeEntry;
          final pending = value.entries
              .where(
                (entry) => entry.status == ComicDownloadQueueStatus.pending,
              )
              .toList(growable: false);
          final failed = value.entries
              .where((entry) => entry.status == ComicDownloadQueueStatus.failed)
              .toList(growable: false);
          return EInkScrollPager(
            child: ListView(
              key: value.isEmpty
                  ? const Key('comic-download-queue-empty')
                  : const Key('comic-download-queue-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _ProgressiveControlSection(
                  snapshot: value,
                  queue: queue,
                  onRunAction: (action, failureMessage) => _runAction(
                    context,
                    action: action,
                    failureMessage: failureMessage,
                  ),
                ),
                if (value.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: Text(l10n.comicDownloadQueueEmpty)),
                  ),
                if (active != null)
                  AppGroupedSection(
                    title: l10n.comicDownloadActive,
                    children: [
                      _ActiveDownloadRow(
                        entry: active,
                        onCancel: () => _runAction(
                          context,
                          action: () => queue.cancel(active.id),
                          failureMessage: (error) =>
                              l10n.comicDownloadCancelFailed(
                                LibraryErrorSummary.resolve(l10n, error),
                              ),
                        ),
                      ),
                    ],
                  ),
                if (pending.isNotEmpty)
                  AppGroupedSection(
                    title: l10n.comicDownloadPending,
                    children: [
                      for (var index = 0; index < pending.length; index++)
                        _PendingDownloadRow(
                          entry: pending[index],
                          position: index + 1,
                          onRemove: () => _runAction(
                            context,
                            action: () => queue.remove(pending[index].id),
                            failureMessage: (error) =>
                                l10n.comicDownloadRemoveFailed(
                                  LibraryErrorSummary.resolve(l10n, error),
                                ),
                          ),
                        ),
                    ],
                  ),
                if (failed.isNotEmpty)
                  AppGroupedSection(
                    title: l10n.comicDownloadFailedSection,
                    children: [
                      for (final entry in failed)
                        _FailedDownloadRow(
                          entry: entry,
                          onRetry: () => _runAction(
                            context,
                            action: () => queue.retry(entry.id),
                            failureMessage: (error) =>
                                l10n.comicDownloadRetryFailed(
                                  LibraryErrorSummary.resolve(l10n, error),
                                ),
                          ),
                          onRemove: () => _runAction(
                            context,
                            action: () => queue.remove(entry.id),
                            failureMessage: (error) =>
                                l10n.comicDownloadRemoveFailed(
                                  LibraryErrorSummary.resolve(l10n, error),
                                ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _runAction(
    BuildContext context, {
    required Future<void> Function() action,
    required String Function(Object error) failureMessage,
  }) async {
    try {
      await action();
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      showTransientSnackBar(context, failureMessage(error));
    }
  }
}

class _ProgressiveControlSection extends StatelessWidget {
  const _ProgressiveControlSection({
    required this.snapshot,
    required this.queue,
    required this.onRunAction,
  });

  final ComicDownloadQueueSnapshot snapshot;
  final ComicDownloadQueue queue;
  final Future<void> Function(
    Future<void> Function() action,
    String Function(Object error) failureMessage,
  )
  onRunAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPaused =
        snapshot.phase == ComicDownloadQueuePhase.pausedByUser ||
        snapshot.phase == ComicDownloadQueuePhase.pausedByAccessDenied;
    final canTogglePause =
        !snapshot.isEmpty &&
        snapshot.phase != ComicDownloadQueuePhase.pausedOffline;
    return AppGroupedSection(
      title: l10n.comicProgressiveQueueTitle,
      children: [
        AppGroupedRow(
          key: const Key('comic-download-pace-row'),
          leading: const Icon(Icons.speed_outlined),
          title: l10n.comicProgressivePaceTitle,
          subtitle: _paceSubtitle(l10n, snapshot.paceTier),
          trailing: AppSelectMenu<ComicDownloadPaceTier>(
            key: const Key('comic-download-pace-menu'),
            value: snapshot.paceTier,
            options: [
              AppSelectOption(
                value: ComicDownloadPaceTier.steady,
                label: l10n.comicProgressivePaceSteady,
              ),
              AppSelectOption(
                value: ComicDownloadPaceTier.gentle,
                label: l10n.comicProgressivePaceGentle,
              ),
            ],
            onSelected: (tier) => onRunAction(
              () => queue.setPaceTier(tier),
              (error) => LibraryErrorSummary.resolve(l10n, error),
            ),
          ),
        ),
        AppGroupedRow(
          key: const Key('comic-download-status-row'),
          leading: Icon(_statusIcon(snapshot.phase)),
          title: _statusTitle(l10n, snapshot),
          subtitle: _statusSubtitle(l10n, snapshot),
          trailing: canTogglePause
              ? TextButton(
                  key: const Key('comic-download-pause-resume-button'),
                  onPressed: () => onRunAction(
                    isPaused ? queue.resume : queue.pause,
                    (error) => LibraryErrorSummary.resolve(l10n, error),
                  ),
                  child: Text(
                    isPaused
                        ? l10n.comicProgressiveResume
                        : l10n.comicProgressivePause,
                  ),
                )
              : null,
        ),
        if (snapshot.failedCount > 0)
          AppGroupedRow(
            key: const Key('comic-download-retry-all-failed-row'),
            leading: const Icon(Icons.refresh),
            title: l10n.comicProgressiveRetryAllFailed(snapshot.failedCount),
            onTap: () => onRunAction(
              queue.retryAllFailed,
              (error) => l10n.comicDownloadRetryFailed(
                LibraryErrorSummary.resolve(l10n, error),
              ),
            ),
          ),
      ],
    );
  }

  String _paceSubtitle(AppLocalizations l10n, ComicDownloadPaceTier tier) {
    return switch (tier) {
      ComicDownloadPaceTier.steady => l10n.comicProgressivePaceSteadyHint,
      ComicDownloadPaceTier.gentle => l10n.comicProgressivePaceGentleHint,
    };
  }

  IconData _statusIcon(ComicDownloadQueuePhase phase) {
    return switch (phase) {
      ComicDownloadQueuePhase.running => Icons.downloading_outlined,
      ComicDownloadQueuePhase.batchResting => Icons.coffee_outlined,
      ComicDownloadQueuePhase.rateLimitCooling => Icons.hourglass_top_outlined,
      ComicDownloadQueuePhase.pausedByUser => Icons.pause_circle_outline,
      ComicDownloadQueuePhase.pausedByAccessDenied => Icons.shield_outlined,
      ComicDownloadQueuePhase.pausedInBackground =>
        Icons.visibility_off_outlined,
      ComicDownloadQueuePhase.pausedOffline => Icons.cloud_off_outlined,
      ComicDownloadQueuePhase.idle => Icons.check_circle_outline,
    };
  }

  String _statusTitle(
    AppLocalizations l10n,
    ComicDownloadQueueSnapshot snapshot,
  ) {
    return switch (snapshot.phase) {
      ComicDownloadQueuePhase.idle => l10n.comicProgressiveStatusIdle,
      ComicDownloadQueuePhase.running => l10n.comicProgressiveStatusRunning(
        snapshot.batchCompletedImages,
        snapshot.batchImageLimit,
      ),
      ComicDownloadQueuePhase.batchResting =>
        l10n.comicProgressiveStatusBatchResting,
      ComicDownloadQueuePhase.rateLimitCooling =>
        l10n.comicProgressiveStatusRateLimitCooling,
      ComicDownloadQueuePhase.pausedByUser =>
        l10n.comicProgressiveStatusPausedByUser,
      ComicDownloadQueuePhase.pausedByAccessDenied =>
        l10n.comicProgressiveStatusPausedByAccessDenied,
      ComicDownloadQueuePhase.pausedInBackground =>
        l10n.comicProgressiveStatusPausedInBackground,
      ComicDownloadQueuePhase.pausedOffline =>
        l10n.comicProgressiveStatusPausedOffline,
    };
  }

  String? _statusSubtitle(
    AppLocalizations l10n,
    ComicDownloadQueueSnapshot snapshot,
  ) {
    final resumeAt = snapshot.nextResumeAt;
    if (resumeAt != null &&
        (snapshot.phase == ComicDownloadQueuePhase.batchResting ||
            snapshot.phase == ComicDownloadQueuePhase.rateLimitCooling)) {
      final local = resumeAt.toLocal();
      final hh = local.hour.toString().padLeft(2, '0');
      final mm = local.minute.toString().padLeft(2, '0');
      return l10n.comicProgressiveResumeAt('$hh:$mm');
    }
    if (snapshot.phase == ComicDownloadQueuePhase.pausedInBackground) {
      return l10n.comicProgressivePausedInBackgroundHint;
    }
    if (snapshot.phase == ComicDownloadQueuePhase.pausedByAccessDenied) {
      return l10n.comicProgressivePausedByAccessDeniedHint;
    }
    return null;
  }
}

/// 正在下载的任务不能共用单行槽位：标题、进度和取消键在同一分组表面内纵向排列。
class _ActiveDownloadRow extends StatelessWidget {
  const _ActiveDownloadRow({required this.entry, required this.onCancel});

  final ComicDownloadQueueEntry entry;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canceling = entry.status == ComicDownloadQueueStatus.cancelRequested;
    return Padding(
      key: ValueKey<String>('comic-download-active-${entry.id}'),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ComicTextResolver.workTitle(
                        l10n,
                        entry.comicTitle,
                        entry.comicId,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${ComicTextResolver.chapterTitle(l10n, entry.episodeTitle, entry.sourceTid)} · '
                      '${canceling ? l10n.comicDownloadCanceling : _progressLabel(l10n, entry)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                key: ValueKey<String>('comic-download-cancel-${entry.id}'),
                tooltip: canceling
                    ? l10n.comicDownloadCanceling
                    : l10n.comicDownloadCancel,
                onPressed: canceling ? null : onCancel,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: AppLinearLoadingBar(
              key: ValueKey<String>('comic-download-progress-${entry.id}'),
              value: _progressValue(entry),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingDownloadRow extends StatelessWidget {
  const _PendingDownloadRow({
    required this.entry,
    required this.position,
    required this.onRemove,
  });

  final ComicDownloadQueueEntry entry;
  final int position;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppGroupedRow(
      key: ValueKey<String>('comic-download-pending-${entry.id}'),
      leading: const Icon(Icons.schedule),
      title: ComicTextResolver.workTitle(l10n, entry.comicTitle, entry.comicId),
      subtitle: l10n.comicDownloadQueuePosition(
        ComicTextResolver.chapterTitle(
          l10n,
          entry.episodeTitle,
          entry.sourceTid,
        ),
        position,
      ),
      trailing: IconButton(
        key: ValueKey<String>('comic-download-remove-${entry.id}'),
        tooltip: l10n.comicDownloadRemove,
        onPressed: onRemove,
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }
}

class _FailedDownloadRow extends StatelessWidget {
  const _FailedDownloadRow({
    required this.entry,
    required this.onRetry,
    required this.onRemove,
  });

  final ComicDownloadQueueEntry entry;
  final VoidCallback onRetry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppGroupedRow(
      key: ValueKey<String>('comic-download-failed-${entry.id}'),
      leading: const Icon(Icons.error_outline),
      title: ComicTextResolver.workTitle(l10n, entry.comicTitle, entry.comicId),
      subtitle: l10n.comicDownloadFailureDetail(
        ComicTextResolver.chapterTitle(
          l10n,
          entry.episodeTitle,
          entry.sourceTid,
        ),
        ComicTextResolver.downloadFailure(l10n, entry.failureCode),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: ValueKey<String>('comic-download-retry-${entry.id}'),
            tooltip: l10n.comicDownloadRetry,
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            key: ValueKey<String>('comic-download-remove-${entry.id}'),
            tooltip: l10n.comicDownloadRemove,
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

String _progressLabel(AppLocalizations l10n, ComicDownloadQueueEntry entry) {
  final total = entry.totalImages;
  return total == null || total <= 0
      ? l10n.comicDownloadResolvingImages
      : l10n.comicDownloadProgress(entry.completedImages, total);
}

double? _progressValue(ComicDownloadQueueEntry entry) {
  final total = entry.totalImages;
  if (total == null || total <= 0) {
    return null;
  }
  return (entry.completedImages / total).clamp(0.0, 1.0).toDouble();
}
