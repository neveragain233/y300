import 'dart:async';
import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:y300/core/eink/eink_hardware_page_keys.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/core/eink/eink_page_ripple.dart';
import 'package:y300/core/network/forum_availability.dart';
import 'package:y300/core/preferences/preference_keys.dart';
import 'package:y300/features/auth/application/auth_session_controller.dart';
import 'package:y300/features/cache/data/providers/image_cache_providers.dart';
import 'package:y300/features/cache/domain/models/forum_image_load_spec.dart';
import 'package:y300/features/cache/domain/models/image_cache_models.dart';
import 'package:y300/features/cache/domain/services/forum_image_precache_service.dart';
import 'package:y300/features/cache/domain/services/image_cache_service.dart';
import 'package:y300/features/comic/data/providers/comic_providers.dart';
import 'package:y300/features/comic/data/providers/comic_reader_service_providers.dart';
import 'package:y300/features/comic/data/services/comic_download_service.dart';
import 'package:y300/features/comic/domain/models/comic_comment_models.dart';
import 'package:y300/features/comic/domain/models/comic_detail_models.dart';
import 'package:y300/features/comic/domain/repositories/comic_repository.dart';
import 'package:y300/features/comic/domain/services/comic_comment_loader.dart';
import 'package:y300/features/comic/domain/services/comic_download_service.dart';
import 'package:y300/features/comic/domain/services/comic_episode_images_fetch_result.dart';
import 'package:y300/features/comic/domain/services/comic_reader_service.dart';
import 'package:y300/features/comic/domain/services/comic_reading_state_writer.dart';
import 'package:y300/features/comic/presentation/comic_reader_page.dart';
import 'package:y300/features/reader_shared/presentation/continuous_image/continuous_image_reader_view.dart';
import 'package:y300/features/thread/data/providers/thread_repository_providers.dart';
import 'package:y300/l10n/app_localizations.dart';

import '../../../test_support/localized_test_app.dart';
import '../../../test_support/page_flow_test_support.dart';
import '../data/comic_comment_fixtures.dart';
import '../data/comic_interaction_fixtures.dart';

class _TestAuth extends AuthSessionController {
  @override
  Future<AuthSessionViewState> build() async =>
      const AuthSessionViewState.signedOut();
}

class _FakeKeysService implements EInkHardwarePageKeysService {
  final StreamController<HardwarePageKeyDirection> controller =
      StreamController<HardwarePageKeyDirection>.broadcast();

  @override
  Stream<HardwarePageKeyDirection> get directions => controller.stream;

  @override
  Future<void> setEnabled(bool enabled) async {}

  @override
  Future<void> dispose() async {
    await controller.close();
  }
}

class _FakeRippleService implements EInkPageRippleService {
  @override
  Future<bool> triggerPageRipple({
    required bool forward,
    required EInkRippleSpeed speed,
  }) async => true;
}

class _FakeComments implements ComicCommentLoader {
  @override
  Future<ComicCommentLoadResult> loadPage({
    int page = 1,
    required String sourceTid,
    ComicCommentCancellationToken? cancellationToken,
  }) async => ComicCommentLoadResult(
    sourceTid: sourceTid,
    status: ComicCommentLoadStatus.success,
    items: List.generate(
      18,
      (i) => ComicCommentItem(
        pid: '${i + 1}',
        authorId: '${i + 1}',
        authorName: 'reader-${i + 1}',
        dateline: '',
        floorNumber: i + 1,
        rawMessage:
            '<p>Comment ${i + 1}</p><p>Long enough body line for scrolling test ${i + 1}.</p>',
        avatarUrl: null,
      ),
    ),
    loadedPages: const {1},
    expectedPages: 1,
  );
}

class _FakeCommentsWithReads implements ComicCommentLoader {
  @override
  Future<ComicCommentLoadResult> loadPage({
    int page = 1,
    required String sourceTid,
    ComicCommentCancellationToken? cancellationToken,
  }) async {
    final posts = List.generate(
      18,
      (i) => commentPost(
        i + 1,
        message:
            '<p>Comment ${i + 1}</p><p>Long enough body line for scrolling test ${i + 1}.</p>',
      ),
    );
    return ComicCommentLoadResult(
      sourceTid: sourceTid,
      status: ComicCommentLoadStatus.success,
      items: [for (final post in posts) ComicCommentItem.fromPost(post, 1)],
      loadedPages: const {1},
      expectedPages: 1,
      reads: {1: commentDetailPage(lastPage: 1, tid: sourceTid, posts: posts)},
    );
  }
}

class _FakeRepository extends Fake implements ComicRepository {
  @override
  Future<ComicDetail?> getComicDetail({required String comicId}) async =>
      ComicDetail(
        comicId: comicId,
        sourceTid: '100',
        sourceFid: '30',
        title: 'Test Comic',
        author: null,
        translationGroup: null,
        coverImageUrl: null,
        updatedAt: DateTime(2026, 1, 1),
        episodeCount: 2,
      );

  @override
  Future<List<ComicEpisodeItem>> getComicEpisodes({
    required String comicId,
    bool descending = true,
  }) async {
    final episodes = <ComicEpisodeItem>[
      const ComicEpisodeItem(
        episodeId: 'yamibo:100:101',
        comicId: 'yamibo:100',
        episodeTitle: 'Ep 1',
        sourceTid: '101',
        sourceUrl: 'thread-101-1-1.html',
        orderIndex: 0,
        publishTimeText: null,
      ),
      const ComicEpisodeItem(
        episodeId: 'yamibo:100:102',
        comicId: 'yamibo:100',
        episodeTitle: 'Ep 2',
        sourceTid: '102',
        sourceUrl: 'thread-102-1-1.html',
        orderIndex: 1,
        publishTimeText: null,
      ),
    ];
    episodes.sort(
      (a, b) => descending
          ? b.orderIndex.compareTo(a.orderIndex)
          : a.orderIndex.compareTo(b.orderIndex),
    );
    return episodes;
  }

  @override
  Future<List<ComicEpisodeImageItem>> getEpisodeImages({
    required String episodeId,
  }) async => List.generate(
    2,
    (index) => ComicEpisodeImageItem(
      episodeId: episodeId,
      imageUrl: 'https://img.test/$episodeId-$index.jpg',
      imageIndex: index,
      cacheStatus: 'none',
      width: 600,
      height: 900,
    ),
  );

  @override
  Future<ComicReadingProgress?> getLastReadProgress({
    required String comicId,
  }) async => null;

  @override
  Future<ComicReadingProgress?> getReadingProgressForEpisode({
    required String comicId,
    required String episodeId,
  }) async => null;

  @override
  Future<List<ComicReadingProgress>> getReadingProgresses({
    required String comicId,
  }) async => const <ComicReadingProgress>[];

  @override
  Future<bool> isInShelf({required String comicId}) async => false;
}

class _FakeService extends Fake implements ComicReaderService {
  @override
  Future<ComicImageCacheResult> cacheImage({
    required String imageUrl,
    String? cacheKey,
    ImageCacheOwnerType? ownerType,
    String? ownerId,
    ImageCacheRole role = ImageCacheRole.comicPage,
    String? episodeId,
    int? imageIndex,
    bool protected = false,
  }) async {
    return ComicImageCacheResult(
      success: true,
      localPath: io.File('assets/noavatar.png').absolute.path,
      cacheKey: cacheKey,
    );
  }

  @override
  Future<ComicEpisodeImagesFetchResult> fetchEpisodeImages(String tid) async =>
      ComicEpisodeImagesFetched(<String>[
        'https://img.test/$tid-0.jpg',
        'https://img.test/$tid-1.jpg',
      ]);

  @override
  Future<void> prefetchImages({required List<String> imageUrls}) async {}
}

class _NoopWriter extends Fake implements ComicReadingStateWriter {
  @override
  Future<bool> isEpisodeRead({
    required String comicId,
    required String episodeId,
  }) async => false;

  @override
  Future<bool> isEpisodeBookmarked({
    required String comicId,
    required String episodeId,
  }) async => false;

  @override
  Future<void> saveProgress({
    required String comicId,
    required String episodeId,
    required int imageIndex,
    required double scrollOffset,
  }) async {}

  @override
  Future<void> markEpisodeCompleted({
    required String comicId,
    required String episodeId,
    required int imageIndex,
    required double scrollOffset,
    required DateTime completedAt,
  }) async {}

  @override
  Future<void> setEpisodeRead({
    required String comicId,
    required String episodeId,
    required bool isRead,
    DateTime? readAt,
  }) async {}
}

class _NoopDownloadService extends Fake implements ComicDownloadService {
  @override
  Future<List<ComicEpisodeImageItem>> getDownloadedEpisodeImages({
    required String comicId,
    required String episodeId,
  }) async => const <ComicEpisodeImageItem>[];
}

class _FakeCacheService extends Fake implements ImageCacheService {
  @override
  Future<CachedImageResult> ensureCached(ImageCacheRequest request) async {
    final localImage = io.File('assets/noavatar.png').absolute;
    return CachedImageResult(
      success: true,
      cacheKey: request.cacheKey,
      localPath: localImage.path,
    );
  }

  @override
  Future<CachedImageResult?> getCached(String cacheKey) async => null;
}

class _NoopPrecache extends Fake implements ForumImagePrecacheService {
  @override
  Future<ForumImagePrecacheResult> ensureDiskCached(
    ForumImageLoadSpec spec,
  ) async => ForumImagePrecacheResult(
    success: true,
    cacheKey: spec.cacheKey,
    localPath: '/cache/${spec.imageIndex}.jpg',
  );

  @override
  Future<ForumImagePrecacheResult> precacheDecoded({
    required BuildContext context,
    required ForumImageLoadSpec spec,
    Size? expectedDisplaySize,
  }) async => ForumImagePrecacheResult(
    success: true,
    decoded: true,
    cacheKey: spec.cacheKey,
    localPath: '/cache/${spec.imageIndex}.jpg',
  );
}

Future<void> _pumpReader(
  WidgetTester tester, {
  required _FakeKeysService keys,
  required bool eInk,
  ComicCommentLoader? comments,
}) async {
  await tester.binding.setSurfaceSize(const Size(1200, 1800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        forumAvailabilityProvider.overrideWith((_) => ForumAvailability()),
        threadRepositoryProvider.overrideWithValue(
          ComicInteractionRepository(),
        ),
        authSessionControllerProvider.overrideWith(_TestAuth.new),
        comicCommentLoaderProvider.overrideWithValue(
          comments ?? _FakeComments(),
        ),
        comicRepositoryProvider.overrideWithValue(_FakeRepository()),
        comicReadingStateWriterProvider.overrideWithValue(_NoopWriter()),
        comicReaderServiceProvider.overrideWith((ref) async => _FakeService()),
        comicDownloadServiceProvider.overrideWithValue(_NoopDownloadService()),
        imageCacheServiceProvider.overrideWithValue(_FakeCacheService()),
        forumImagePrecacheServiceProvider.overrideWithValue(_NoopPrecache()),
        einkHardwarePageKeysServiceProvider.overrideWithValue(keys),
        einkPageRippleServiceProvider.overrideWithValue(_FakeRippleService()),
      ],
      child: EInkModeScope(
        enabled: eInk,
        child: const LocalizedTestApp(
          home: ComicReaderPage(
            comicId: 'yamibo:100',
            episodeId: 'yamibo:100:101',
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'floating comment button visibility follows last image, menu, and settings switch',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'reader_pref_mode': 'ltr',
      });
      final keys = _FakeKeysService();
      addTearDown(keys.dispose);

      await _pumpReader(tester, keys: keys, eInk: false);

      expect(
        find.byKey(const Key('comic-reader-error-source-tags')),
        findsNothing,
      );
      expect(find.byKey(const Key('comic-reader-page-opening')), findsNothing);
      expect(find.byKey(const Key('comic-reader-engine')), findsOneWidget);
      expect(find.byKey(const Key('comic-reader-page-view')), findsOneWidget);
      expect(
        find.byKey(const Key('comic-reader-chapter-comment-button')),
        findsNothing,
      );

      final pageController = tester
          .widget<PageView>(find.byKey(const Key('comic-reader-page-view')))
          .controller!;
      pageController.jumpToPage(1);
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.byKey(const Key('comic-reader-chapter-comment-button')),
        findsOneWidget,
      );

      // Opening reader menu hides the floating button.
      await tester.tapAt(
        tester.getCenter(
          find.byKey(const Key('shared-reader-center-tap-zone')),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        find.byKey(const Key('comic-reader-chapter-comment-button')),
        findsNothing,
      );

      // Opening display settings and disabling the switch keeps it hidden after menu closes.
      await tester.tap(
        find.byKey(const Key('shared-reader-bottom-action-display')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 100));
      final l10n = AppLocalizations.of(
        tester.element(
          find.byKey(const Key('comic-reader-display-settings-sheet')),
        ),
      );
      await tester.tap(find.text(l10n.novelReading));
      await tester.pump(const Duration(milliseconds: 150));
      final switchFinder = find.byKey(
        const Key('comic-reader-chapter-comment-dock-switch'),
      );
      expect(switchFinder, findsOneWidget);
      await tester.tap(switchFinder);
      await tester.pump(const Duration(milliseconds: 150));
      Navigator.of(tester.element(switchFinder)).pop();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 250));

      expect(
        find.byKey(const Key('comic-reader-chapter-comment-button')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'eink hardware keys scroll ComicCommentPage and return control to reader on pop',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'reader_pref_mode': 'ltr',
        PreferenceKeys.readerHardwarePageKeys.name: true,
      });
      final keys = _FakeKeysService();
      addTearDown(keys.dispose);

      await _pumpReader(
        tester,
        keys: keys,
        eInk: true,
        comments: _FakeCommentsWithReads(),
      );

      // Advance to last image (index 1) with hardware key.
      keys.controller.add(HardwarePageKeyDirection.next);
      await tester.pump(const Duration(milliseconds: 220));
      expect(
        tester.widget<PageView>(find.byType(PageView)).controller?.page,
        1,
      );
      expect(
        find.byKey(const Key('comic-reader-chapter-comment-button')),
        findsOneWidget,
      );

      // Open independent comment page.
      await tester.tap(
        find.byKey(const Key('comic-reader-chapter-comment-button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byKey(const Key('comic-comment-page')), findsOneWidget);
      expect(find.byKey(const Key('comic-comment-page-loading')), findsNothing);
      expect(find.byKey(const Key('comic-comment-list')), findsOneWidget);
      expect(find.byKey(const Key('comic-comment-action-bar')), findsOneWidget);

      final commentList = tester.widget<ListView>(
        find.byKey(const Key('comic-comment-list')),
      );
      final commentScroll = commentList.controller!;
      expect(commentScroll.offset, 0);

      // Hardware key scrolls comment list while comment page is on top.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      keys.controller.add(HardwarePageKeyDirection.next);
      await tester.pump(const Duration(milliseconds: 220));
      expect(commentScroll.offset, greaterThan(0));

      // Pop back to comic reader; hardware key returns to comic paging and advances chapter.
      await tapBack(
        tester,
        within: find.byKey(const Key('comic-comment-page')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('comic-comment-page')), findsNothing);

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      keys.controller.add(HardwarePageKeyDirection.next);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester
            .widget<ContinuousImageReaderView>(
              find.byType(ContinuousImageReaderView),
            )
            .items
            .first
            .ownerId,
        'yamibo:100:102',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'tapping next episode button on ComicCommentPage pops and opens next chapter',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'reader_pref_mode': 'ltr',
      });
      final keys = _FakeKeysService();
      addTearDown(keys.dispose);

      await _pumpReader(tester, keys: keys, eInk: false);

      final pageController = tester
          .widget<PageView>(find.byKey(const Key('comic-reader-page-view')))
          .controller!;
      pageController.jumpToPage(1);
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(
        find.byKey(const Key('comic-reader-chapter-comment-button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(
        find.byKey(const Key('comic-comment-page-next-episode')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.byKey(const Key('comic-comment-page')), findsNothing);
      expect(
        tester
            .widget<ContinuousImageReaderView>(
              find.byType(ContinuousImageReaderView),
            )
            .items
            .first
            .ownerId,
        'yamibo:100:102',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'inline selection on ComicCommentPage suspends EInk pager and dismisses on next episode',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'reader_pref_mode': 'ltr',
        PreferenceKeys.readerHardwarePageKeys.name: true,
      });
      final keys = _FakeKeysService();
      addTearDown(keys.dispose);

      await _pumpReader(
        tester,
        keys: keys,
        eInk: true,
        comments: _FakeCommentsWithReads(),
      );

      final pageController = tester
          .widget<PageView>(find.byKey(const Key('comic-reader-page-view')))
          .controller!;
      pageController.jumpToPage(1);
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(
        find.byKey(const Key('comic-reader-chapter-comment-button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 100));

      final commentListFinder = find.byKey(const Key('comic-comment-list'));
      expect(commentListFinder, findsOneWidget);
      final initialListElement = tester.element(commentListFinder);
      expect(find.byKey(const Key('eink-corner-page-down')), findsOneWidget);

      await tester.longPress(
        find.descendant(
          of: find.byKey(const Key('comic-comment-card-1')),
          matching: find.textContaining('Comment 1', findRichText: true),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byKey(const Key('thread-post-select-copy-action')));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(SelectionArea), findsOneWidget);
      expect(tester.element(commentListFinder), same(initialListElement));
      expect(find.byKey(const Key('eink-corner-page-down')), findsNothing);

      // Navigating to next episode dismisses selection cleanly and opens episode.
      await tester.tap(
        find.byKey(const Key('comic-comment-page-next-episode')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.byType(SelectionArea), findsNothing);
      expect(find.byKey(const Key('comic-comment-page')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
