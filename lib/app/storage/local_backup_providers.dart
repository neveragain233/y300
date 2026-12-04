import 'package:y300/core/links/external_link_opener.dart';
import 'package:y300/features/messages/application/message_channel_access_controller.dart';
import 'package:y300/features/reader_shared/application/active_reader_session.dart';
import 'package:y300/features/recent_search/application/recent_searches_controller.dart';
import 'package:y300/features/blacklist/application/blacklist_display_preferences_controller.dart';
import 'package:y300/features/content_filter/application/content_filter_exemptions.dart';
import 'package:y300/features/content_filter/application/whitelisted_users_controller.dart';
import 'package:y300/features/content_filter/application/blocked_keywords_controller.dart';
import 'package:y300/features/content_filter/application/blocked_threads_controller.dart';
import 'package:y300/app/settings/bold_font_provider.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/reader_fullscreen_provider.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/hardware_page_keys_provider.dart';
import 'package:y300/features/thread/presentation/thread_controls_preferences_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:y300/app/navigation/main_navigation_settings_controller.dart';
import 'package:y300/app/settings/app_appearance_controller.dart';
import 'package:y300/core/persistence/app_database.dart';
import 'package:y300/features/backup/data/services/file_picker_local_backup_file_gateway.dart';
import 'package:y300/features/backup/data/services/local_backup_service.dart';
import 'package:y300/features/backup/domain/services/local_backup_file_gateway.dart';
import 'package:y300/features/backup/domain/services/local_backup_operations.dart';
import 'package:y300/features/backup/domain/services/local_backup_post_restore_refresher.dart';
import 'package:y300/features/backup/domain/services/local_backup_restore_guard.dart';
import 'package:y300/features/comic/data/providers/comic_download_queue_providers.dart';
import 'package:y300/features/comic/presentation/controllers/comic_chapter_comment_dock_controller.dart';
import 'package:y300/features/comic/domain/models/comic_download_queue_models.dart';
import 'package:y300/features/composer_shared/data/providers/composer_preferences_providers.dart';
import 'package:y300/features/content_rendering_shared/content_rendering.dart';
import 'package:y300/features/history/data/providers/history_providers.dart';
import 'package:y300/features/history/presentation/controllers/history_controller.dart';
import 'package:y300/features/library_shared/data/providers/library_task_progress_providers.dart';
import 'package:y300/features/library_shared/domain/models/library_models.dart';
import 'package:y300/features/library_shared/domain/services/library_shelf_refresh_bus.dart';
import 'package:y300/features/library_shared/domain/services/library_task_progress_hub.dart';
import 'package:y300/features/novel/presentation/controllers/novel_chapter_interactions_dock_controller.dart';
import 'package:y300/features/novel/presentation/controllers/novel_chapter_open_mode_controller.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/reader_preferences_provider.dart';

final localBackupFileGatewayProvider = Provider<LocalBackupFileGateway>((ref) {
  return FilePickerLocalBackupFileGateway();
});

final localBackupRestoreGuardProvider = Provider<LocalBackupRestoreGuard>((
  ref,
) {
  return _LibraryTaskHubRestoreGuard(
    ref.watch(libraryTaskProgressHubProvider),
    ref.watch(comicDownloadQueueSnapshotProvider),
  );
});

final localBackupServiceProvider = Provider<LocalBackupOperations>((ref) {
  final historyManager = ref.watch(historyDatabaseManagerProvider);
  final fileGateway = ref.watch(localBackupFileGatewayProvider);
  final restoreGuard = ref.watch(localBackupRestoreGuardProvider);
  return LocalBackupService(
    openAppDatabase: AppDatabase.open,
    openHistoryDatabase: historyManager.open,
    fileGateway: fileGateway,
    restoreGuard: restoreGuard,
    loadAppVersion: _loadAppVersionSafe,
  );
});

final localBackupPostRestoreRefresherProvider =
    Provider<LocalBackupPostRestoreRefresher>((ref) {
      return _AppLocalBackupPostRestoreRefresher(ref);
    });

Future<String> _loadAppVersionSafe() async {
  try {
    final info = await PackageInfo.fromPlatform();
    final build = info.buildNumber.trim();
    return build.isEmpty ? info.version : '${info.version}+$build';
  } catch (_) {
    return 'unknown';
  }
}

final class _LibraryTaskHubRestoreGuard implements LocalBackupRestoreGuard {
  const _LibraryTaskHubRestoreGuard(
    this._hub,
    this._comicDownloadQueueSnapshot,
  );

  final LibraryTaskProgressHub _hub;
  final ValueListenable<ComicDownloadQueueSnapshot> _comicDownloadQueueSnapshot;

  @override
  Future<bool> hasActiveBackgroundTasks() async {
    for (final module in LibraryModuleKey.values) {
      if (_hub.progressFor(module).value?.active == true) {
        return true;
      }
    }
    if (_comicDownloadQueueSnapshot.value.entries.any(
      (entry) => entry.isActive,
    )) {
      return true;
    }
    return false;
  }
}

final class _AppLocalBackupPostRestoreRefresher
    implements LocalBackupPostRestoreRefresher {
  const _AppLocalBackupPostRestoreRefresher(this._ref);

  final Ref _ref;

  @override
  Future<void> refreshAfterRestore() async {
    _ref
        .read(libraryShelfRefreshBusProvider)
        .notify(
          modules: const <LibraryModuleKey>{
            LibraryModuleKey.comic,
            LibraryModuleKey.novel,
            LibraryModuleKey.favorite,
            LibraryModuleKey.bookshelf,
          },
          reason: 'local_backup_restore',
          source: LibraryMutationSource.localBackupRestore,
        );

    if (_ref.exists(historyControllerProvider)) {
      try {
        await _ref.read(historyControllerProvider).refresh();
      } catch (_) {
        // Next open reads restored rows directly.
      }
    }

    if (_ref.exists(comicDownloadQueueServiceProvider)) {
      try {
        await _ref.read(comicDownloadQueueServiceProvider).refreshSnapshot();
      } catch (_) {
        // Cleared runtime queue will also reload on next open.
      }
    }

    _ref.invalidate(threadControlsPreferencesControllerProvider);
    _ref.invalidate(hardwarePageKeysEnabledProvider);
    _ref.invalidate(hardwarePageKeyDirectionModeProvider);
    _ref.invalidate(readerFullscreenEnabledProvider);
    _ref.invalidate(boldFontEnabledProvider);
    _ref.invalidate(blockedThreadsControllerProvider);
    _ref.invalidate(blockedKeywordsControllerProvider);
    _ref.invalidate(keywordFilterPreferencesControllerProvider);
    _ref.invalidate(whitelistedUsersControllerProvider);
    _ref.invalidate(exemptSubForumIdsProvider);
    _ref.invalidate(blacklistDisplayPreferencesControllerProvider);
    _ref.invalidate(recentSearchesControllerProvider);
    _ref.invalidate(restoreReaderPreferenceProvider);
    _ref.invalidate(messageChannelAccessProvider);
    _ref.invalidate(externalBrowserPreferenceProvider);
    _ref.invalidate(appAppearanceControllerProvider);
    _ref.invalidate(mainNavigationSettingsControllerProvider);
    _ref.invalidate(forumHtmlReaderPreferencesControllerProvider);
    _ref.invalidate(readerPreferencesControllerProvider);
    _ref.invalidate(comicChapterCommentDockControllerProvider);
    _ref.invalidate(novelChapterOpenModeControllerProvider);
    _ref.invalidate(novelChapterInteractionsDockControllerProvider);
    _ref.invalidate(composerPreferencesControllerProvider);
  }
}
