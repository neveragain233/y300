import 'package:y300/features/comic/domain/services/comic_progressive_download_policy.dart';

enum ComicDownloadQueueStatus { pending, running, cancelRequested, failed }

enum ComicDownloadQueuePhase {
  idle,
  running,
  batchResting,
  rateLimitCooling,
  pausedByUser,
  pausedByAccessDenied,
  pausedInBackground,
  pausedOffline,
}

enum ComicDownloadFailureCode {
  workUnavailable,
  episodeUnavailable,
  noImages,
  imageDownloadFailed,
  rateLimited,
  accessDenied,
  networkTransient,
  storageFailed,
  unknown,
}

extension ComicDownloadFailureCodeCodec on ComicDownloadFailureCode {
  String get storageValue => 'comic_download_$name';

  static ComicDownloadFailureCode fromStorage(String? value) {
    return ComicDownloadFailureCode.values.firstWhere(
      (code) => code.storageValue == value,
      orElse: () => ComicDownloadFailureCode.unknown,
    );
  }
}

extension ComicDownloadQueueStatusX on ComicDownloadQueueStatus {
  String get dbValue => switch (this) {
    ComicDownloadQueueStatus.pending => 'pending',
    ComicDownloadQueueStatus.running => 'running',
    ComicDownloadQueueStatus.cancelRequested => 'cancel_requested',
    ComicDownloadQueueStatus.failed => 'failed',
  };

  static ComicDownloadQueueStatus fromDbValue(String value) => switch (value) {
    'running' => ComicDownloadQueueStatus.running,
    'cancel_requested' => ComicDownloadQueueStatus.cancelRequested,
    'failed' => ComicDownloadQueueStatus.failed,
    _ => ComicDownloadQueueStatus.pending,
  };
}

final class ComicDownloadTarget {
  const ComicDownloadTarget({
    required this.comicId,
    required this.episodeId,
    required this.comicTitle,
    required this.episodeTitle,
  });

  final String comicId;
  final String episodeId;
  final String comicTitle;
  final String episodeTitle;
}

final class ComicDownloadQueueEntry {
  const ComicDownloadQueueEntry({
    required this.id,
    required this.comicId,
    required this.episodeId,
    required this.comicTitle,
    required this.episodeTitle,
    required this.status,
    required this.completedImages,
    required this.totalImages,
    required this.createdAt,
    required this.updatedAt,
    this.lastError,
  });

  final int id;
  final String comicId;
  final String episodeId;
  final String comicTitle;
  final String episodeTitle;
  final ComicDownloadQueueStatus status;
  final int completedImages;
  final int? totalImages;
  final String? lastError;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isActive =>
      status == ComicDownloadQueueStatus.pending ||
      status == ComicDownloadQueueStatus.running ||
      status == ComicDownloadQueueStatus.cancelRequested;

  ComicDownloadFailureCode get failureCode =>
      ComicDownloadFailureCodeCodec.fromStorage(lastError);

  String get sourceTid {
    final prefix = '$comicId:';
    return episodeId.startsWith(prefix)
        ? episodeId.substring(prefix.length)
        : episodeId;
  }
}

final class ComicDownloadQueueSnapshot {
  const ComicDownloadQueueSnapshot({
    required this.entries,
    this.phase = ComicDownloadQueuePhase.idle,
    this.nextResumeAt,
    this.batchCompletedImages = 0,
    this.batchImageLimit = 40,
    this.paceTier = ComicDownloadPaceTier.steady,
  });

  final List<ComicDownloadQueueEntry> entries;
  final ComicDownloadQueuePhase phase;
  final DateTime? nextResumeAt;
  final int batchCompletedImages;
  final int batchImageLimit;
  final ComicDownloadPaceTier paceTier;

  ComicDownloadQueueEntry? get activeEntry {
    for (final entry in entries) {
      if (entry.status == ComicDownloadQueueStatus.running ||
          entry.status == ComicDownloadQueueStatus.cancelRequested) {
        return entry;
      }
    }
    return null;
  }

  int get waitingCount => entries
      .where((entry) => entry.status == ComicDownloadQueueStatus.pending)
      .length;

  int get failedCount => entries
      .where((entry) => entry.status == ComicDownloadQueueStatus.failed)
      .length;

  bool get isEmpty => entries.isEmpty;

  static const empty = ComicDownloadQueueSnapshot(
    entries: <ComicDownloadQueueEntry>[],
  );
}

final class ComicDownloadEnqueueResult {
  const ComicDownloadEnqueueResult({
    required this.requestedCount,
    required this.enqueuedCount,
    required this.deduplicatedCount,
    required this.skippedDownloadedCount,
  });

  final int requestedCount;
  final int enqueuedCount;
  final int deduplicatedCount;
  final int skippedDownloadedCount;

  int get acceptedCount => enqueuedCount + deduplicatedCount;
}

final class ComicDownloadRepositoryEnqueueResult {
  const ComicDownloadRepositoryEnqueueResult({
    required this.enqueuedCount,
    required this.deduplicatedCount,
  });

  final int enqueuedCount;
  final int deduplicatedCount;
}
