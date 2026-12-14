import 'dart:async';

import 'package:continuous_image_geometry/continuous_image_geometry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y300/features/cache/domain/models/forum_image_load_spec.dart';
import 'package:y300/features/cache/domain/models/image_cache_models.dart';
import 'package:y300/features/cache/domain/services/forum_image_precache_service.dart';
import 'package:y300/features/reader_shared/domain/continuous_image/continuous_image.dart';
import 'package:y300/features/reader_shared/domain/metrics/reader_performance_metrics.dart';
import 'package:y300/features/reader_shared/presentation/engine/reader_capability.dart';
import 'package:y300/features/reader_shared/presentation/services/reader_image_session_preload_coordinator.dart';
import 'package:y300/features/reader_shared/presentation/services/reader_image_session_store.dart';

void main() {
  group('ReaderImageSessionPreloadCoordinator retry and priority', () {
    testWidgets(
      'failed preload is not recorded as finished and can be re-scheduled after clearFailedTasks',
      (tester) async {
        final store = ReaderImageSessionStore();
        addTearDown(store.dispose);
        final metrics = ReaderPerformanceMetricsCollector();
        final coordinator = ReaderImageSessionPreloadCoordinator(
          sessionStore: store,
          performanceMetrics: metrics,
        );
        addTearDown(coordinator.dispose);
        final content = _content(count: 1);
        coordinator.resetSession(
          readerOwnerId: content.ownerId,
          items: content.items,
        );
        final binding = store.bindingFor(content.items.single);
        final service = _SequentialPrecacheService(<ForumImagePrecacheResult>[
          const ForumImagePrecacheResult(
            success: false,
            failureReason: 'network_error',
          ),
          const ForumImagePrecacheResult(
            success: true,
            decoded: true,
            cacheKey: 'cache-0',
            localPath: '/cache/recovered.jpg',
          ),
        ]);
        late BuildContext readerContext;
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              readerContext = context;
              return const SizedBox.shrink();
            },
          ),
        );

        coordinator.submitWindow(
          context: readerContext,
          content: content,
          focusIndex: 0,
          scrollDirection: ContinuousImageScrollDirection.idle,
          capability: _TestCapability(),
          precacheService: service,
        );
        await tester.pump();
        expect(binding.value.status, ReaderImageSessionStatus.failed);
        expect(service.decodedSpecs, hasLength(1));

        // While failed cooldown is active, another ordinary window does not
        // spam retries or falsely report a cache hit.
        coordinator.submitWindow(
          context: readerContext,
          content: content,
          focusIndex: 0,
          scrollDirection: ContinuousImageScrollDirection.idle,
          capability: _TestCapability(),
          precacheService: service,
        );
        await tester.pump();
        expect(service.decodedSpecs, hasLength(1));
        expect(metrics.snapshot.preloadHitCount, 0);

        // After clearing failed tasks (e.g. foreground resume), the window can
        // schedule the image again and recover it.
        coordinator.clearFailedTasks();
        coordinator.submitWindow(
          context: readerContext,
          content: content,
          focusIndex: 0,
          scrollDirection: ContinuousImageScrollDirection.idle,
          capability: _TestCapability(),
          precacheService: service,
        );
        await tester.pump();
        expect(service.decodedSpecs, hasLength(2));
        expect(binding.value.status, ReaderImageSessionStatus.decoded);
        expect(binding.value.localPath, '/cache/recovered.jpg');
      },
    );

    testWidgets(
      'pauseBackgroundPreloads cancels non-retry work without marking slots failed',
      (tester) async {
        final store = ReaderImageSessionStore();
        addTearDown(store.dispose);
        final service = _ScopedBlockingPrecacheService();
        final coordinator = ReaderImageSessionPreloadCoordinator(
          policy: const ReaderImageSessionPreloadPolicy(maxConcurrentTasks: 1),
          sessionStore: store,
        );
        addTearDown(coordinator.dispose);
        final content = _content(count: 3);
        coordinator.resetSession(
          readerOwnerId: content.ownerId,
          items: content.items,
        );
        final binding0 = store.bindingFor(content.items[0]);
        final binding1 = store.bindingFor(content.items[1]);
        late BuildContext readerContext;
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              readerContext = context;
              return const SizedBox.shrink();
            },
          ),
        );

        coordinator.submitWindow(
          context: readerContext,
          content: content,
          focusIndex: 0,
          scrollDirection: ContinuousImageScrollDirection.forward,
          capability: _TestCapability(),
          precacheService: service,
        );
        expect(coordinator.runningTaskCount, 1);
        expect(coordinator.pendingTaskCount, 2);

        coordinator.pauseBackgroundPreloads();
        expect(coordinator.pendingTaskCount, 0);
        expect(service.scopes.single.isActive, isFalse);

        service.completeNext(ForumImagePrecacheResult.cancelled);
        await tester.pump();

        expect(binding0.value.status, ReaderImageSessionStatus.idle);
        expect(binding1.value.status, ReaderImageSessionStatus.idle);
        expect(coordinator.runningTaskCount, 0);

        // Resubmitting after resume should schedule the cancelled image again.
        coordinator.submitWindow(
          context: readerContext,
          content: content,
          focusIndex: 0,
          scrollDirection: ContinuousImageScrollDirection.forward,
          capability: _TestCapability(),
          precacheService: service,
        );
        expect(
          service.startedSpecs.where((s) => s.imageIndex == 0),
          hasLength(2),
        );
      },
    );

    testWidgets(
      'passes high priority for retry and seek tasks and normal for window prefetches',
      (tester) async {
        final service = _PrioritizedRecordingPrecacheService();
        final coordinator = ReaderImageSessionPreloadCoordinator();
        addTearDown(coordinator.dispose);
        final content = _content(count: 6);
        late BuildContext readerContext;
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              readerContext = context;
              return const SizedBox.shrink();
            },
          ),
        );

        coordinator.submitWindow(
          context: readerContext,
          content: content,
          focusIndex: 0,
          scrollDirection: ContinuousImageScrollDirection.forward,
          capability: _TestCapability(),
          precacheService: service,
        );
        await tester.pump();
        expect(
          service.calls.every(
            (call) => call.priority == ForumImagePrecachePriority.normal,
          ),
          isTrue,
        );

        service.calls.clear();
        coordinator.promoteSeekTarget(
          context: readerContext,
          content: content,
          index: 5,
          capability: _TestCapability(),
          precacheService: service,
        );
        await coordinator.prepareOne(
          context: readerContext,
          content: content,
          index: 0,
          capability: _TestCapability(),
          precacheService: service,
          force: true,
        );
        await tester.pump();

        expect(service.calls, hasLength(2));
        expect(
          service.calls.every(
            (call) => call.priority == ForumImagePrecachePriority.high,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'forced retry cancels an older running window preload for the same image so late failure cannot abort retrying',
      (tester) async {
        final store = ReaderImageSessionStore();
        addTearDown(store.dispose);
        final service = _ScopedBlockingPrecacheService();
        final coordinator = ReaderImageSessionPreloadCoordinator(
          policy: const ReaderImageSessionPreloadPolicy(maxConcurrentTasks: 2),
          sessionStore: store,
        );
        addTearDown(coordinator.dispose);
        final content = _content(count: 1);
        coordinator.resetSession(
          readerOwnerId: content.ownerId,
          items: content.items,
        );
        final binding = store.bindingFor(content.items.single);
        late BuildContext readerContext;
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              readerContext = context;
              return const SizedBox.shrink();
            },
          ),
        );

        coordinator.submitWindow(
          context: readerContext,
          content: content,
          focusIndex: 0,
          scrollDirection: ContinuousImageScrollDirection.idle,
          capability: _TestCapability(),
          precacheService: service,
        );
        expect(service.startedSpecs, hasLength(1));
        expect(service.scopes.first.isActive, isTrue);

        // User starts an explicit forced retry while the old window task is still running.
        store.beginRetry(
          readerOwnerId: content.ownerId,
          itemId: content.items.single.id,
          generation: store.generation,
        );
        final retryFuture = coordinator.prepareOne(
          context: readerContext,
          content: content,
          index: 0,
          capability: _TestCapability(),
          precacheService: service,
          force: true,
        );
        expect(service.scopes.first.isActive, isFalse);
        expect(service.startedSpecs, hasLength(2));

        // Old window task finishes late with failure -> must be ignored while retry is in flight.
        service.completeNext(
          const ForumImagePrecacheResult(
            success: false,
            failureReason: 'old_timeout',
          ),
        );
        await tester.pump();
        expect(binding.value.status, ReaderImageSessionStatus.retrying);

        // New retry task succeeds.
        service.completeNext(
          const ForumImagePrecacheResult(
            success: true,
            decoded: true,
            cacheKey: 'cache-0',
            localPath: '/cache/0.jpg',
          ),
        );
        final result = await retryFuture;
        await tester.pump();
        expect(result?.result.success, isTrue);
        expect(binding.value.status, ReaderImageSessionStatus.decoded);
        expect(binding.value.localPath, '/cache/0.jpg');
      },
    );
  });
}

ReaderContent _content({required int count}) {
  return ReaderContent(
    ownerId: 'reader-owner',
    items: List<ContinuousImageItem>.generate(count, (index) {
      return ContinuousImageItem(
        ownerId: 'reader-owner',
        id: 'reader-owner:$index',
        url: 'https://img.test/$index.jpg',
        cacheKey: 'cache-$index',
        index: index,
        sourceKind: ContinuousImageSourceKind.threadImageReader,
      );
    }),
  );
}

class _TestCapability extends ReaderCapability {
  @override
  ReaderContent get content => _content(count: 1);

  @override
  String? get imageReferer => null;

  @override
  ReaderTitleSpec titleFor(ReaderEngineContext context) {
    return const ReaderTitleSpec(title: 'reader');
  }

  @override
  Widget buildImageContent(BuildContext context, ReaderImageBuildSpec spec) {
    return const SizedBox.shrink();
  }

  @override
  ImageCacheRequest cacheRequestFor(ContinuousImageItem item) {
    return ImageCacheRequest(
      cacheKey: item.cacheKey,
      sourceUrl: item.url,
      ownerType: ImageCacheOwnerType.thread,
      ownerId: item.ownerId,
      role: ImageCacheRole.threadInline,
      imageIndex: item.index,
      retentionClass: ImageRetentionClass.recentReader,
    );
  }

  @override
  ForumImageLoadSpec? imageLoadSpecFor(ContinuousImageItem item) {
    return ForumImageLoadSpec(
      kind: ForumImageKind.threadInline,
      url: Uri.parse(item.url),
      ownerId: item.ownerId,
      ownerType: ImageCacheOwnerType.thread,
      imageIndex: item.index,
      cacheKey: item.cacheKey,
      retentionClass: ImageRetentionClass.recentReader,
    );
  }
}

class _PrioritizedRecordingPrecacheService
    implements ForumImagePrecacheService, PrioritizedForumImagePrecacheService {
  final calls =
      <({ForumImageLoadSpec spec, ForumImagePrecachePriority priority})>[];

  @override
  Future<ForumImagePrecacheResult> ensureDiskCached(ForumImageLoadSpec spec) =>
      ensureDiskCachedPrioritized(spec, scope: ForumImageWorkToken());

  @override
  Future<ForumImagePrecacheResult> ensureDiskCachedScoped(
    ForumImageLoadSpec spec, {
    required ForumImageWorkScope scope,
  }) => ensureDiskCachedPrioritized(spec, scope: scope);

  @override
  Future<ForumImagePrecacheResult> ensureDiskCachedPrioritized(
    ForumImageLoadSpec spec, {
    required ForumImageWorkScope scope,
    ForumImagePrecachePriority priority = ForumImagePrecachePriority.normal,
  }) async {
    calls.add((spec: spec, priority: priority));
    return ForumImagePrecacheResult(
      success: true,
      cacheKey: spec.cacheKey,
      localPath: '/cache/${spec.imageIndex}.jpg',
    );
  }

  @override
  Future<ForumImagePrecacheResult> precacheDecoded({
    required BuildContext context,
    required ForumImageLoadSpec spec,
    Size? expectedDisplaySize,
  }) => precacheDecodedPrioritized(
    context: context,
    spec: spec,
    scope: ForumImageWorkToken(),
    expectedDisplaySize: expectedDisplaySize,
  );

  @override
  Future<ForumImagePrecacheResult> precacheDecodedScoped({
    required BuildContext context,
    required ForumImageLoadSpec spec,
    required ForumImageWorkScope scope,
    Size? expectedDisplaySize,
  }) => precacheDecodedPrioritized(
    context: context,
    spec: spec,
    scope: scope,
    expectedDisplaySize: expectedDisplaySize,
  );

  @override
  Future<ForumImagePrecacheResult> precacheDecodedPrioritized({
    required BuildContext context,
    required ForumImageLoadSpec spec,
    required ForumImageWorkScope scope,
    Size? expectedDisplaySize,
    int? maxDecodedBytes,
    ForumImagePrecachePriority priority = ForumImagePrecachePriority.normal,
  }) async {
    calls.add((spec: spec, priority: priority));
    return ForumImagePrecacheResult(
      success: true,
      decoded: true,
      cacheKey: spec.cacheKey,
      localPath: '/cache/${spec.imageIndex}.jpg',
    );
  }
}

class _SequentialPrecacheService implements ForumImagePrecacheService {
  _SequentialPrecacheService(this.results);

  final List<ForumImagePrecacheResult> results;
  final decodedSpecs = <ForumImageLoadSpec>[];

  @override
  Future<ForumImagePrecacheResult> ensureDiskCached(
    ForumImageLoadSpec spec,
  ) async {
    throw StateError('Unexpected disk-only request');
  }

  @override
  Future<ForumImagePrecacheResult> precacheDecoded({
    required BuildContext context,
    required ForumImageLoadSpec spec,
    Size? expectedDisplaySize,
  }) async {
    decodedSpecs.add(spec);
    return results.removeAt(0);
  }
}

class _ScopedBlockingPrecacheService
    implements ForumImagePrecacheService, ScopedForumImagePrecacheService {
  final startedSpecs = <ForumImageLoadSpec>[];
  final scopes = <ForumImageWorkScope>[];
  final _completers = <Completer<ForumImagePrecacheResult>>[];

  void completeNext([
    ForumImagePrecacheResult result = const ForumImagePrecacheResult(
      success: true,
    ),
  ]) {
    final completer = _completers.firstWhere((item) => !item.isCompleted);
    completer.complete(result);
  }

  @override
  Future<ForumImagePrecacheResult> ensureDiskCached(ForumImageLoadSpec spec) =>
      _start(spec, null);

  @override
  Future<ForumImagePrecacheResult> precacheDecoded({
    required BuildContext context,
    required ForumImageLoadSpec spec,
    Size? expectedDisplaySize,
  }) => _start(spec, null);

  @override
  Future<ForumImagePrecacheResult> ensureDiskCachedScoped(
    ForumImageLoadSpec spec, {
    required ForumImageWorkScope scope,
  }) => _start(spec, scope);

  @override
  Future<ForumImagePrecacheResult> precacheDecodedScoped({
    required BuildContext context,
    required ForumImageLoadSpec spec,
    required ForumImageWorkScope scope,
    Size? expectedDisplaySize,
  }) => _start(spec, scope);

  Future<ForumImagePrecacheResult> _start(
    ForumImageLoadSpec spec,
    ForumImageWorkScope? scope,
  ) {
    startedSpecs.add(spec);
    if (scope != null) {
      scopes.add(scope);
    }
    final completer = Completer<ForumImagePrecacheResult>();
    _completers.add(completer);
    return completer.future;
  }
}
