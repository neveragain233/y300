import 'dart:async';

import 'package:continuous_image_geometry/continuous_image_geometry.dart';
import 'package:flutter/widgets.dart';
import 'package:y300/features/cache/domain/services/forum_image_precache_service.dart';
import 'package:y300/features/reader_shared/domain/continuous_image/continuous_image.dart';
import 'package:y300/features/reader_shared/presentation/engine/reader_capability.dart';
import 'package:y300/features/reader_shared/presentation/engine/reader_image_session_coordinator.dart';
import 'package:y300/features/reader_shared/presentation/services/reader_image_session_preload_coordinator.dart';
import 'package:y300/features/reader_shared/presentation/services/reader_image_session_store.dart';

/// Coordinates reader image retries, cascade recovery, and foreground resume
/// recovery while respecting app lifecycle and route visibility.
final class ReaderImageRecoveryController {
  ReaderImageRecoveryController({
    required ReaderImageSessionStore sessionStore,
    required ReaderImageSessionPreloadCoordinator preloadCoordinator,
    required bool Function() isMounted,
    required ReaderCapability Function() readCapability,
    required List<ContinuousImageItem> Function() readItems,
    required int Function() readFocusIndex,
    required ReaderImageSessionToken? Function() readCurrentSession,
    required bool Function(ReaderImageSessionToken? session) isCurrentSession,
    required BuildContext Function() readContext,
    required ForumImagePrecacheService Function() readPrecacheService,
    required Size? Function() expectedPreloadDisplaySize,
    required void Function({
      required int focusIndex,
      required ContinuousImageScrollDirection scrollDirection,
    })
    submitIdlePreloadWindow,
  }) : _sessionStore = sessionStore,
       _preloadCoordinator = preloadCoordinator,
       _isMounted = isMounted,
       _readCapability = readCapability,
       _readItems = readItems,
       _readFocusIndex = readFocusIndex,
       _readCurrentSession = readCurrentSession,
       _isCurrentSession = isCurrentSession,
       _readContext = readContext,
       _readPrecacheService = readPrecacheService,
       _expectedPreloadDisplaySize = expectedPreloadDisplaySize,
       _submitIdlePreloadWindow = submitIdlePreloadWindow;

  final ReaderImageSessionStore _sessionStore;
  final ReaderImageSessionPreloadCoordinator _preloadCoordinator;
  final bool Function() _isMounted;
  final ReaderCapability Function() _readCapability;
  final List<ContinuousImageItem> Function() _readItems;
  final int Function() _readFocusIndex;
  final ReaderImageSessionToken? Function() _readCurrentSession;
  final bool Function(ReaderImageSessionToken? session) _isCurrentSession;
  final BuildContext Function() _readContext;
  final ForumImagePrecacheService Function() _readPrecacheService;
  final Size? Function() _expectedPreloadDisplaySize;
  final void Function({
    required int focusIndex,
    required ContinuousImageScrollDirection scrollDirection,
  })
  _submitIdlePreloadWindow;

  final _imageRetryInFlight = <(int, String)>{};
  bool _isAppResumed = true;
  bool _wasBackgrounded = false;
  bool _isCurrentRoute = true;
  bool _pendingForegroundRecovery = false;

  bool get canPreload => _isAppResumed && _isCurrentRoute;

  void syncInitialLifecycleState(AppLifecycleState? state) {
    _isAppResumed = state == null || state == AppLifecycleState.resumed;
  }

  void handleRouteVisibilityChanged({
    required bool isCurrent,
    required VoidCallback scheduleDeferredRecovery,
  }) {
    final becameCurrent = isCurrent && !_isCurrentRoute;
    _isCurrentRoute = isCurrent;
    if (becameCurrent && _pendingForegroundRecovery && _isAppResumed) {
      scheduleDeferredRecovery();
    }
  }

  void handleAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _isAppResumed = false;
      _wasBackgrounded = true;
      _preloadCoordinator.pauseBackgroundPreloads();
      _readCapability().onAppPaused();
      return;
    }
    if (state == AppLifecycleState.resumed) {
      _isAppResumed = true;
      if (_wasBackgrounded) {
        _wasBackgrounded = false;
        _pendingForegroundRecovery = true;
        tryRecoverAfterForegroundResume();
      }
    }
  }

  void clearPendingRecovery() {
    _pendingForegroundRecovery = false;
  }

  void tryRecoverAfterForegroundResume() {
    if (!_isMounted() ||
        !_isAppResumed ||
        !_isCurrentRoute ||
        !_pendingForegroundRecovery) {
      return;
    }
    _pendingForegroundRecovery = false;
    _recoverAfterForegroundResume();
  }

  void _recoverAfterForegroundResume() {
    if (!_isMounted() || !_isAppResumed || !_isCurrentRoute) {
      return;
    }
    final items = _readItems();
    final session = _readCurrentSession();
    if (items.isEmpty || session == null || !_isCurrentSession(session)) {
      return;
    }
    _preloadCoordinator.clearFailedTasks();
    final maxItemIndex = items.length - 1;
    final focusIndex = _readFocusIndex().clamp(0, maxItemIndex).toInt();
    final minIndex = (focusIndex - 1).clamp(0, maxItemIndex).toInt();
    final maxIndex = (focusIndex + 3).clamp(0, maxItemIndex).toInt();
    final failedInWindow = _sortedFailedIndicesInRange(
      focusIndex: focusIndex,
      minIndex: minIndex,
      maxIndex: maxIndex,
    );
    for (final index in failedInWindow) {
      unawaited(retryImage(index));
    }
    _submitIdlePreloadWindow(
      focusIndex: focusIndex,
      scrollDirection: ContinuousImageScrollDirection.idle,
    );
  }

  Future<void> retryImage(int index, {bool cascadeOnSuccess = false}) async {
    final items = _readItems();
    final capability = _readCapability();
    final content = capability.content;
    if (!_isMounted() || items.isEmpty || index < 0 || index >= items.length) {
      return;
    }
    final item = items[index];
    final ownerId = content.ownerId;
    final revision = content.sessionRevision;
    final session = _readCurrentSession();
    final storeGeneration = _sessionStore.generation;
    // 离开后重新打开同一章，章节编号与修订号都可能相同。
    final retryIdentity = (storeGeneration, item.id);
    if (!_imageRetryInFlight.add(retryIdentity)) {
      return;
    }
    _sessionStore.beginRetry(
      readerOwnerId: ownerId,
      itemId: item.id,
      generation: storeGeneration,
    );
    var retryCompletedSuccessfully = false;
    String? failureReason;
    try {
      try {
        await capability.beforeImageRetry(item: item, index: index);
      } catch (_) {
        // Business recovery is best effort. Preserve the original direct
        // image retry even when the chapter probe cannot be confirmed.
      }
      final latestItems = _readItems();
      if (!_isMounted() ||
          !_isCurrentSession(session) ||
          index >= latestItems.length) {
        return;
      }
      final currentItem = latestItems[index];
      if (currentItem.id != item.id || currentItem.url != item.url) {
        return;
      }
      final result = await _preloadCoordinator.prepareOne(
        context: _readContext(),
        content: ReaderContent(
          ownerId: ownerId,
          items: latestItems,
          initialIndex: content.initialIndex,
          sessionRevision: revision,
        ),
        index: index,
        capability: capability,
        precacheService: _readPrecacheService(),
        expectedDisplaySize: _expectedPreloadDisplaySize(),
        force: true,
      );
      if (result != null && result.applied && result.result.success) {
        retryCompletedSuccessfully = true;
      } else {
        failureReason = result?.result.failureReason;
      }
    } finally {
      if (!retryCompletedSuccessfully) {
        _sessionStore.finishRetryFailed(
          readerOwnerId: ownerId,
          itemId: item.id,
          generation: storeGeneration,
          failureReason: failureReason,
        );
      }
      _imageRetryInFlight.remove(retryIdentity);
    }
    if (retryCompletedSuccessfully && cascadeOnSuccess) {
      _cascadeRecoverNearbyFailedImages(
        succeededIndex: index,
        expectedSession: session,
      );
    }
  }

  void _cascadeRecoverNearbyFailedImages({
    required int succeededIndex,
    required ReaderImageSessionToken? expectedSession,
  }) {
    final items = _readItems();
    if (!_isMounted() ||
        !canPreload ||
        !_isCurrentSession(expectedSession) ||
        items.isEmpty) {
      return;
    }
    _preloadCoordinator.clearFailedTasks();
    final maxItemIndex = items.length - 1;
    final focusIndex = _readFocusIndex().clamp(0, maxItemIndex).toInt();
    final minIndex =
        (focusIndex < succeededIndex ? focusIndex : succeededIndex) - 1;
    final maxIndex =
        (focusIndex > succeededIndex ? focusIndex : succeededIndex) + 3;
    final clampedMin = minIndex.clamp(0, maxItemIndex).toInt();
    final clampedMax = maxIndex.clamp(0, maxItemIndex).toInt();
    final failedNeighbors = _sortedFailedIndicesInRange(
      focusIndex: focusIndex,
      minIndex: clampedMin,
      maxIndex: clampedMax,
      excludedIndex: succeededIndex,
    );
    for (final neighborIndex in failedNeighbors) {
      unawaited(retryImage(neighborIndex));
    }
  }

  List<int> _sortedFailedIndicesInRange({
    required int focusIndex,
    required int minIndex,
    required int maxIndex,
    int? excludedIndex,
  }) {
    final indices =
        _sessionStore
            .failedItemIndices()
            .where(
              (index) =>
                  index != excludedIndex &&
                  index >= minIndex &&
                  index <= maxIndex,
            )
            .toList()
          ..sort((left, right) {
            final dist = (left - focusIndex).abs().compareTo(
              (right - focusIndex).abs(),
            );
            if (dist != 0) {
              return dist;
            }
            // Prefer recovering images ahead of the current page in forward reading.
            return right.compareTo(left);
          });
    return indices;
  }
}
