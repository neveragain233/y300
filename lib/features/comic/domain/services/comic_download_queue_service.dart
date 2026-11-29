import 'dart:async';
import 'dart:io' as io;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:y300/features/comic/domain/models/comic_download_queue_models.dart';
import 'package:y300/features/comic/domain/repositories/comic_download_queue_repository.dart';
import 'package:y300/features/comic/domain/services/comic_download_execution.dart';
import 'package:y300/features/comic/domain/services/comic_download_queue.dart';
import 'package:y300/features/comic/domain/services/comic_download_service.dart';
import 'package:y300/features/comic/domain/services/comic_progressive_download_policy.dart';
import 'package:y300/features/library_shared/domain/models/library_models.dart';
import 'package:y300/features/library_shared/domain/repositories/library_state_repository.dart';
import 'package:y300/features/library_shared/domain/services/library_shelf_refresh_bus.dart';
import 'package:y300/features/storage/domain/storage_root_access_gate.dart';

final class ComicDownloadQueueService implements ComicDownloadQueue {
  ComicDownloadQueueService({
    required ComicDownloadQueueRepository queueRepository,
    required ComicDownloadService downloadService,
    required LibraryStateRepository libraryStateRepository,
    required LibraryShelfRefreshBus shelfRefreshBus,
    required StorageRootAccessGate storageRootAccessGate,
    ValueNotifier<ComicDownloadQueueSnapshot>? snapshotNotifier,
    DateTime Function()? nowProvider,
    AdaptiveComicDownloadGovernor? governor,
    ComicProgressiveBackoffPolicy backoffPolicy =
        const ComicProgressiveBackoffPolicy(),
    math.Random? random,
    Future<void> Function(ComicDownloadPaceTier tier)? onPaceTierChanged,
  }) : _queueRepository = queueRepository,
       _downloadService = downloadService,
       _downloadAvailabilityChecker =
           downloadService is ComicDownloadAvailabilityChecker
           ? downloadService as ComicDownloadAvailabilityChecker
           : null,
       _libraryStateRepository = libraryStateRepository,
       _shelfRefreshBus = shelfRefreshBus,
       _storageRootAccessGate = storageRootAccessGate,
       _nowProvider = nowProvider ?? DateTime.now,
       _governor = governor,
       _backoffPolicy = backoffPolicy,
       _random = random ?? math.Random(),
       _onPaceTierChanged = onPaceTierChanged,
       _paceTier = governor?.paceTier ?? ComicDownloadPaceTier.steady,
       _snapshot =
           snapshotNotifier ??
           ValueNotifier<ComicDownloadQueueSnapshot>(
             ComicDownloadQueueSnapshot.empty,
           ),
       _ownsSnapshotNotifier = snapshotNotifier == null;

  final ComicDownloadQueueRepository _queueRepository;
  final ComicDownloadService _downloadService;
  final ComicDownloadAvailabilityChecker? _downloadAvailabilityChecker;
  final LibraryStateRepository _libraryStateRepository;
  final LibraryShelfRefreshBus _shelfRefreshBus;
  final StorageRootAccessGate _storageRootAccessGate;
  final DateTime Function() _nowProvider;
  final AdaptiveComicDownloadGovernor? _governor;
  final ComicProgressiveBackoffPolicy _backoffPolicy;
  final math.Random _random;
  final Future<void> Function(ComicDownloadPaceTier tier)? _onPaceTierChanged;
  final ValueNotifier<ComicDownloadQueueSnapshot> _snapshot;
  final bool _ownsSnapshotNotifier;
  final Map<int, ComicDownloadCancellationToken> _tokens =
      <int, ComicDownloadCancellationToken>{};
  final Map<int, ComicDownloadQueueEntry> _runningEntries =
      <int, ComicDownloadQueueEntry>{};

  bool _started = false;
  bool _disposed = false;
  bool _processing = false;
  bool _pumpRequested = false;
  bool _pausedOffline = false;
  bool _pausedByUser = false;
  bool _pausedByAccessDenied = false;
  bool _appInForeground = true;
  ComicDownloadPaceTier _paceTier;
  DateTime? _cooldownUntil;
  bool _coolingForRateLimit = false;
  Timer? _wakeTimer;
  int _batchCompletedImages = 0;
  int _consecutiveRateLimits = 0;
  int _consecutiveAccessDenied = 0;
  int _consecutiveNetworkTransient = 0;
  Future<void>? _startFuture;
  Future<void>? _pumpFuture;

  @override
  ValueListenable<ComicDownloadQueueSnapshot> get snapshot => _snapshot;

  @override
  Future<ComicDownloadEnqueueResult> enqueueTargets(
    Iterable<ComicDownloadTarget> targets,
  ) {
    return _storageRootAccessGate.runWithAccess(() => _enqueueTargets(targets));
  }

  Future<ComicDownloadEnqueueResult> _enqueueTargets(
    Iterable<ComicDownloadTarget> targets,
  ) async {
    final normalized = <ComicDownloadTarget>[];
    var requested = 0;
    var skippedDownloaded = 0;
    final seen = <String>{};
    for (final target in targets) {
      final comicId = target.comicId.trim();
      final episodeId = target.episodeId.trim();
      if (comicId.isEmpty || episodeId.isEmpty) {
        continue;
      }
      requested += 1;
      final identity = '$comicId\n$episodeId';
      if (!seen.add(identity)) {
        continue;
      }
      final state = await _libraryStateRepository.getEpisodeState(
        moduleKey: LibraryModuleKey.comic,
        episodeId: episodeId,
      );
      if (state?.isDownloaded == true) {
        final checker = _downloadAvailabilityChecker;
        final hasValidDownload =
            checker == null ||
            await checker.hasValidEpisodeDownload(
              comicId: comicId,
              episodeId: episodeId,
            );
        if (hasValidDownload) {
          skippedDownloaded += 1;
          continue;
        }
        await _libraryStateRepository.upsertEpisodeState(
          moduleKey: LibraryModuleKey.comic,
          episodeId: episodeId,
          workId: comicId,
          isDownloaded: false,
          downloadedAt: null,
        );
      }
      normalized.add(
        ComicDownloadTarget(
          comicId: comicId,
          episodeId: episodeId,
          comicTitle: _displayTitle(target.comicTitle, comicId),
          episodeTitle: _displayTitle(target.episodeTitle, episodeId),
        ),
      );
    }

    final result = await _queueRepository.enqueueTargets(
      normalized,
      now: _nowProvider(),
    );
    await _refreshSnapshot();
    if (!_started) {
      await start();
    } else {
      _schedulePump();
    }
    return ComicDownloadEnqueueResult(
      requestedCount: requested,
      enqueuedCount: result.enqueuedCount,
      deduplicatedCount: result.deduplicatedCount,
      skippedDownloadedCount: skippedDownloaded,
    );
  }

  @override
  Future<void> start() {
    return _storageRootAccessGate.runWithAccess(_start);
  }

  Future<void> _start() async {
    if (_disposed) {
      return;
    }
    if (_started) {
      _schedulePump();
      return;
    }
    final activeStart = _startFuture;
    if (activeStart != null) {
      await activeStart;
      _schedulePump();
      return;
    }

    late final Future<void> startFuture;
    startFuture = _initialize().whenComplete(() {
      if (identical(_startFuture, startFuture)) {
        _startFuture = null;
      }
    });
    _startFuture = startFuture;
    await startFuture;
    _schedulePump();
  }

  Future<void> _initialize() async {
    await _queueRepository.recoverInterrupted(now: _nowProvider());
    await _refreshSnapshot();
    _started = true;
  }

  @override
  Future<void> cancel(int taskId) async {
    _tokens[taskId]?.cancel();
    await _queueRepository.requestCancel(id: taskId, now: _nowProvider());
    final deleted = await _queueRepository.deleteIfNotRunning(taskId);
    if (!deleted) {
      await _queueRepository.requestCancel(id: taskId, now: _nowProvider());
      _tokens[taskId]?.cancel();
    }
    await _refreshSnapshot();
  }

  @override
  Future<void> retry(int taskId) async {
    await _storageRootAccessGate.runWithAccess(() async {
      await _queueRepository.retry(id: taskId, now: _nowProvider());
      _clearPauseGatesForManualResume();
      await _refreshSnapshot();
      if (_started) {
        _schedulePump();
      } else {
        await _start();
      }
    });
  }

  @override
  Future<void> retryAllFailed() async {
    await _storageRootAccessGate.runWithAccess(() async {
      await _queueRepository.retryAllFailed(now: _nowProvider());
      _clearPauseGatesForManualResume();
      await _refreshSnapshot();
      if (_started) {
        _schedulePump();
      } else {
        await _start();
      }
    });
  }

  @override
  Future<void> remove(int taskId) async {
    await cancel(taskId);
  }

  @override
  Future<void> cancelEpisode(String comicId, String episodeId) async {
    final matching = <int, ComicDownloadQueueEntry>{
      for (final entry in _snapshot.value.entries)
        if (entry.comicId == comicId && entry.episodeId == episodeId)
          entry.id: entry,
      for (final entry in _runningEntries.values)
        if (entry.comicId == comicId && entry.episodeId == episodeId)
          entry.id: entry,
    };
    for (final entry in matching.values) {
      await cancel(entry.id);
    }
    await _queueRepository.deleteByEpisode(comicId, episodeId);
    await _refreshSnapshot();
  }

  @override
  Future<void> cancelComic(String comicId) async {
    final matching = <int, ComicDownloadQueueEntry>{
      for (final entry in _snapshot.value.entries)
        if (entry.comicId == comicId) entry.id: entry,
      for (final entry in _runningEntries.values)
        if (entry.comicId == comicId) entry.id: entry,
    };
    for (final entry in matching.values) {
      await cancel(entry.id);
    }
    await _queueRepository.deleteByComic(comicId);
    await _refreshSnapshot();
  }

  @override
  Future<void> pause() async {
    _pausedByUser = true;
    _cancelWakeTimer();
    _cooldownUntil = null;
    _coolingForRateLimit = false;
    await _refreshSnapshot();
  }

  @override
  Future<void> resume() async {
    _clearPauseGatesForManualResume();
    await _refreshSnapshot();
    if (_started) {
      _schedulePump();
    } else {
      await start();
    }
  }

  @override
  Future<void> setPaceTier(ComicDownloadPaceTier tier) async {
    _paceTier = tier;
    _governor?.paceTier = tier;
    await _onPaceTierChanged?.call(tier);
    await _refreshSnapshot();
  }

  void _clearPauseGatesForManualResume() {
    _pausedByUser = false;
    _pausedByAccessDenied = false;
    _cooldownUntil = null;
    _coolingForRateLimit = false;
    _coolingResetCounters();
    _cancelWakeTimer();
  }

  void _coolingResetCounters() {
    _consecutiveRateLimits = 0;
    _consecutiveAccessDenied = 0;
    _consecutiveNetworkTransient = 0;
  }

  @visibleForTesting
  Future<void> drainForTest() async {
    while (!_disposed) {
      final future = _pumpFuture;
      if (future != null) {
        await future;
      } else {
        await _pump();
      }
      if (_pumpFuture == null && !_processing) {
        return;
      }
    }
  }

  void dispose() {
    _disposed = true;
    _cancelWakeTimer();
    for (final token in _tokens.values) {
      token.cancel();
    }
    _tokens.clear();
    _runningEntries.clear();
    if (_ownsSnapshotNotifier) {
      _snapshot.dispose();
    }
  }

  void setPaused(bool paused) {
    if (_pausedOffline == paused) return;
    _pausedOffline = paused;
    unawaited(_refreshSnapshot());
    if (!paused && _started) _schedulePump();
  }

  void setAppInForeground(bool inForeground) {
    if (_appInForeground == inForeground) return;
    _appInForeground = inForeground;
    unawaited(_refreshSnapshot());
    if (inForeground && _started) _schedulePump();
  }

  bool get _isGateBlocked =>
      _pausedOffline ||
      _pausedByUser ||
      _pausedByAccessDenied ||
      !_appInForeground ||
      _isInCooldown();

  bool _isInCooldown() {
    final until = _cooldownUntil;
    if (until == null) return false;
    return _nowProvider().isBefore(until);
  }

  void _cancelWakeTimer() {
    _wakeTimer?.cancel();
    _wakeTimer = null;
  }

  void _scheduleWakeAt(DateTime until) {
    _cancelWakeTimer();
    if (_disposed) return;
    final delay = until.difference(_nowProvider());
    if (delay <= Duration.zero) {
      _cooldownUntil = null;
      _coolingForRateLimit = false;
      _schedulePump();
      return;
    }
    _wakeTimer = Timer(delay, () {
      _wakeTimer = null;
      if (_disposed) return;
      _cooldownUntil = null;
      _coolingForRateLimit = false;
      unawaited(_refreshSnapshot());
      _schedulePump();
    });
  }

  void _schedulePump() {
    if (_disposed || _isGateBlocked) {
      return;
    }
    if (_processing || _pumpFuture != null) {
      _pumpRequested = true;
      return;
    }
    _pumpRequested = false;
    late final Future<void> scheduled;
    scheduled = Future<void>.microtask(_pump).whenComplete(() {
      if (identical(_pumpFuture, scheduled)) {
        _pumpFuture = null;
      }
      if (_pumpRequested && !_disposed && !_isGateBlocked) {
        _schedulePump();
      }
    });
    _pumpFuture = scheduled;
  }

  Future<void> _pump() async {
    if (_disposed || _processing || _isGateBlocked) {
      return;
    }
    _processing = true;
    try {
      while (!_disposed && !_isGateBlocked) {
        final entry = await _queueRepository.claimNext(now: _nowProvider());
        if (entry == null) {
          return;
        }
        final token = ComicDownloadCancellationToken();
        _tokens[entry.id] = token;
        _runningEntries[entry.id] = entry;
        final persisted = await _queueRepository.getById(entry.id);
        if (persisted == null ||
            persisted.status == ComicDownloadQueueStatus.cancelRequested) {
          token.cancel();
        }
        await _refreshSnapshot();
        await _runEntry(entry, token);
      }
    } finally {
      _processing = false;
    }
  }

  Future<void> _runEntry(
    ComicDownloadQueueEntry entry,
    ComicDownloadCancellationToken token,
  ) async {
    var lastCompleted = entry.completedImages;
    int? lastTotal = entry.totalImages;
    var networkImagesInEpisode = 0;

    final observer = _QueueProgressObserver(
      onProgress: (completed, total) async {
        lastCompleted = completed;
        lastTotal = total;
        await _queueRepository.updateProgress(
          id: entry.id,
          completedImages: completed,
          totalImages: total,
          now: _nowProvider(),
        );
        await _refreshSnapshot();
      },
      onNetworkImage: () async {
        networkImagesInEpisode += 1;
      },
    );
    try {
      await _downloadService.downloadEpisode(
        comicId: entry.comicId,
        episodeId: entry.episodeId,
        observer: observer,
        cancellationToken: token,
      );
      token.throwIfCancellationRequested();
      await _libraryStateRepository.upsertEpisodeState(
        moduleKey: LibraryModuleKey.comic,
        episodeId: entry.episodeId,
        workId: entry.comicId,
        isDownloaded: true,
        downloadedAt: _nowProvider(),
      );
      await _queueRepository.delete(entry.id);
      _decayBackoffCounters();
      _shelfRefreshBus.notify(
        modules: const <LibraryModuleKey>{LibraryModuleKey.comic},
        reason: 'comic_download_completed',
        source: LibraryMutationSource.bulkDownload,
        workId: entry.comicId,
        payload: <String, Object?>{'episodeId': entry.episodeId},
      );
      if (networkImagesInEpisode > 0) {
        await _applyPostEpisodeRestIfNeeded(networkImagesInEpisode);
      }
    } on ComicDownloadCanceledException {
      await _queueRepository.delete(entry.id);
    } catch (error) {
      final code = _stableFailureCode(error);
      await _handleEntryFailure(
        entry: entry,
        code: code,
        completedImages: lastCompleted,
        totalImages: lastTotal,
      );
    } finally {
      _tokens.remove(entry.id);
      _runningEntries.remove(entry.id);
      await _refreshSnapshot();
    }
  }

  void _decayBackoffCounters() {
    if (_consecutiveRateLimits > 0) _consecutiveRateLimits -= 1;
    if (_consecutiveAccessDenied > 0) _consecutiveAccessDenied -= 1;
    if (_consecutiveNetworkTransient > 0) _consecutiveNetworkTransient -= 1;
  }

  Future<void> _applyPostEpisodeRestIfNeeded(int networkImagesInEpisode) async {
    final entries = await _queueRepository.loadVisibleEntries();
    final hasMorePending = entries.any(
      (item) => item.status == ComicDownloadQueueStatus.pending,
    );
    if (!hasMorePending) {
      return;
    }
    final config = ComicDownloadPaceConfig.forTier(_paceTier);
    _batchCompletedImages += networkImagesInEpisode;
    final Duration restDuration;
    if (_batchCompletedImages >= config.batchImageLimit) {
      _batchCompletedImages = 0;
      restDuration = config.nextBatchRest(_random);
    } else {
      restDuration = config.nextEpisodeRest(_random);
    }
    if (restDuration <= Duration.zero) {
      return;
    }
    final until = _nowProvider().add(restDuration);
    _cooldownUntil = until;
    _coolingForRateLimit = false;
    _scheduleWakeAt(until);
  }

  Future<void> _handleEntryFailure({
    required ComicDownloadQueueEntry entry,
    required ComicDownloadFailureCode code,
    required int completedImages,
    required int? totalImages,
  }) async {
    if (code == ComicDownloadFailureCode.rateLimited) {
      _consecutiveRateLimits += 1;
    } else if (code == ComicDownloadFailureCode.accessDenied) {
      _consecutiveAccessDenied += 1;
    } else if (code == ComicDownloadFailureCode.networkTransient) {
      _consecutiveNetworkTransient += 1;
    }

    final decision = _backoffPolicy.evaluate(
      code: code,
      consecutiveRateLimits: _consecutiveRateLimits,
      consecutiveAccessDenied: _consecutiveAccessDenied,
      consecutiveNetworkTransient: _consecutiveNetworkTransient,
    );

    if (decision.shouldRetry) {
      final now = _nowProvider();
      await _queueRepository.requeueWithProgress(
        id: entry.id,
        completedImages: completedImages,
        totalImages: totalImages,
        now: now,
      );
      final until = now.add(decision.delay);
      _cooldownUntil = until;
      _coolingForRateLimit = true;
      _scheduleWakeAt(until);
      return;
    }

    await _queueRepository.markFailed(
      id: entry.id,
      error: code.storageValue,
      now: _nowProvider(),
    );
    if (decision.pauseForAccessDenied) {
      _pausedByAccessDenied = true;
      _cooldownUntil = null;
      _coolingForRateLimit = false;
      _cancelWakeTimer();
    } else if (decision.pauseForRateLimitExhausted) {
      _pausedByUser = true;
      _cooldownUntil = null;
      _coolingForRateLimit = false;
      _cancelWakeTimer();
    }
  }

  Future<void> refreshSnapshot() => _refreshSnapshot();

  Future<void> _refreshSnapshot() async {
    final entries = await _queueRepository.loadVisibleEntries();
    if (!_disposed) {
      final config = ComicDownloadPaceConfig.forTier(_paceTier);
      _snapshot.value = ComicDownloadQueueSnapshot(
        entries: entries,
        phase: _resolvePhase(entries),
        nextResumeAt: _cooldownUntil,
        batchCompletedImages: _batchCompletedImages,
        batchImageLimit: config.batchImageLimit,
        paceTier: _paceTier,
      );
    }
  }

  ComicDownloadQueuePhase _resolvePhase(List<ComicDownloadQueueEntry> entries) {
    final hasWork = entries.any((e) => e.isActive);
    if (_pausedOffline) {
      return ComicDownloadQueuePhase.pausedOffline;
    }
    if (_pausedByAccessDenied) {
      return ComicDownloadQueuePhase.pausedByAccessDenied;
    }
    if (_pausedByUser) {
      return ComicDownloadQueuePhase.pausedByUser;
    }
    if (!_appInForeground && hasWork) {
      return ComicDownloadQueuePhase.pausedInBackground;
    }
    if (_isInCooldown()) {
      return _coolingForRateLimit
          ? ComicDownloadQueuePhase.rateLimitCooling
          : ComicDownloadQueuePhase.batchResting;
    }
    if (hasWork) {
      return ComicDownloadQueuePhase.running;
    }
    return ComicDownloadQueuePhase.idle;
  }

  String _displayTitle(String value, String fallback) {
    final normalized = value.trim();
    return normalized.isEmpty ? fallback : normalized;
  }

  ComicDownloadFailureCode _stableFailureCode(Object error) {
    if (error is ComicDownloadFailedException) {
      return error.code;
    }
    if (error is io.FileSystemException) {
      return ComicDownloadFailureCode.storageFailed;
    }
    return ComicDownloadFailureCode.unknown;
  }
}

final class _QueueProgressObserver
    implements ComicDownloadNetworkProgressObserver {
  const _QueueProgressObserver({
    required this.onProgress,
    required this.onNetworkImage,
  });

  final Future<void> Function(int completed, int total) onProgress;
  final Future<void> Function() onNetworkImage;

  @override
  Future<void> onImagesResolved(int totalImages) {
    return onProgress(0, totalImages);
  }

  @override
  Future<void> onImageCompleted({
    required int completedImages,
    required int totalImages,
  }) {
    return onProgress(completedImages, totalImages);
  }

  @override
  Future<void> onNetworkImageCompleted() {
    return onNetworkImage();
  }
}
