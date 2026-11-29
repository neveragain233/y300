import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/network/forum_availability.dart';
import 'package:y300/core/persistence/app_database.dart';
import 'package:y300/core/preferences/preference_keys.dart';
import 'package:y300/core/preferences/preferences_providers.dart';
import 'package:y300/features/comic/data/repositories/local_comic_download_queue_repository.dart';
import 'package:y300/features/comic/data/services/comic_download_service.dart';
import 'package:y300/features/comic/domain/models/comic_download_queue_models.dart';
import 'package:y300/features/comic/domain/repositories/comic_download_queue_repository.dart';
import 'package:y300/features/comic/domain/services/comic_download_queue.dart';
import 'package:y300/features/comic/domain/services/comic_download_queue_service.dart';
import 'package:y300/features/comic/domain/services/comic_progressive_download_policy.dart';
import 'package:y300/features/library_shared/data/providers/library_state_providers.dart';
import 'package:y300/features/library_shared/domain/services/library_shelf_refresh_bus.dart';
import 'package:y300/features/storage/data/storage_providers.dart';

final comicDownloadQueueRepositoryProvider =
    Provider<ComicDownloadQueueRepository>((ref) {
      return LocalComicDownloadQueueRepository.lazy(() => AppDatabase.open());
    });

final _comicDownloadQueueSnapshotNotifierProvider =
    Provider<ValueNotifier<ComicDownloadQueueSnapshot>>((ref) {
      final notifier = ValueNotifier<ComicDownloadQueueSnapshot>(
        ComicDownloadQueueSnapshot.empty,
      );
      ref.onDispose(notifier.dispose);
      return notifier;
    });

final comicDownloadQueueServiceProvider = Provider<ComicDownloadQueueService>((
  ref,
) {
  final rawGovernor = ref.watch(comicDownloadImageRequestGovernorProvider);
  final governor = rawGovernor is AdaptiveComicDownloadGovernor
      ? rawGovernor
      : null;
  final preferences = ref.watch(preferencesStoreProvider);
  final service = ComicDownloadQueueService(
    queueRepository: ref.watch(comicDownloadQueueRepositoryProvider),
    downloadService: ref.watch(comicDownloadServiceProvider),
    libraryStateRepository: ref.watch(libraryStateRepositoryProvider),
    shelfRefreshBus: ref.watch(libraryShelfRefreshBusProvider),
    storageRootAccessGate: ref.watch(storageRootAccessGateProvider),
    snapshotNotifier: ref.watch(_comicDownloadQueueSnapshotNotifierProvider),
    governor: governor,
    onPaceTierChanged: (tier) => preferences.write(
      PreferenceKeys.comicDownloadPaceTierV1,
      tier.storageValue,
    ),
  );
  unawaited(
    preferences.read(PreferenceKeys.comicDownloadPaceTierV1).then((raw) {
      final tier = ComicDownloadPaceTier.fromStorage(raw);
      return service.setPaceTier(tier);
    }),
  );
  ref.listen(
    forumAvailabilityProvider.select((state) => state.blocked),
    (_, blocked) => service.setPaused(blocked),
    fireImmediately: true,
  );
  final lifecycleObserver = _ComicDownloadQueueLifecycleObserver(service);
  WidgetsBinding.instance.addObserver(lifecycleObserver);
  final initialLifecycle = WidgetsBinding.instance.lifecycleState;
  if (initialLifecycle != null) {
    service.setAppInForeground(initialLifecycle == AppLifecycleState.resumed);
  }
  ref.onDispose(() {
    WidgetsBinding.instance.removeObserver(lifecycleObserver);
    service.dispose();
  });
  return service;
});

final comicDownloadQueueProvider = Provider<ComicDownloadQueue>((ref) {
  return ref.watch(comicDownloadQueueServiceProvider);
});

final comicDownloadQueueSnapshotProvider =
    Provider<ValueListenable<ComicDownloadQueueSnapshot>>((ref) {
      return ref.watch(_comicDownloadQueueSnapshotNotifierProvider);
    });

final class _ComicDownloadQueueLifecycleObserver with WidgetsBindingObserver {
  const _ComicDownloadQueueLifecycleObserver(this._service);

  final ComicDownloadQueueService _service;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _service.setAppInForeground(state == AppLifecycleState.resumed);
  }
}
