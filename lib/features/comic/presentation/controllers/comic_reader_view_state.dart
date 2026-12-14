import 'package:y300/features/comic/domain/models/comic_detail_models.dart';
import 'package:y300/features/comic/domain/services/comic_episode_sequence.dart';
import 'package:y300/features/comic/presentation/comic_presentation_models.dart';

class ComicReaderArgs {
  const ComicReaderArgs({
    required this.comicId,
    required this.episodeId,
    this.openPolicy = ComicEpisodeOpenPolicy.resumeIfUnread,
  });

  final String comicId;
  final String episodeId;
  final ComicEpisodeOpenPolicy openPolicy;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ComicReaderArgs &&
        other.comicId == comicId &&
        other.episodeId == episodeId &&
        other.openPolicy == openPolicy;
  }

  @override
  int get hashCode => Object.hash(comicId, episodeId, openPolicy);
}

class ComicReaderImageState {
  const ComicReaderImageState({
    required this.imageUrl,
    required this.imageIndex,
    required this.cacheStatus,
    this.cacheKey,
    this.localPath,
    this.cacheLocalPath,
    this.width,
    this.height,
    this.failed = false,
    this.retryRevision = 0,
  });

  final String imageUrl;
  final int imageIndex;
  final String cacheStatus;
  final String? cacheKey;
  final String? localPath;
  final String? cacheLocalPath;
  final int? width;
  final int? height;
  final bool failed;
  final int retryRevision;

  String? get effectiveLocalPath {
    final local = localPath?.trim();
    if (local != null && local.isNotEmpty) {
      return local;
    }
    final legacy = cacheLocalPath?.trim();
    return legacy == null || legacy.isEmpty ? null : legacy;
  }

  bool get hasCachedLocalFile {
    return cacheStatus == 'done' && effectiveLocalPath != null;
  }

  ComicReaderImageState copyWith({
    String? cacheStatus,
    String? cacheKey,
    String? localPath,
    String? cacheLocalPath,
    int? width,
    int? height,
    bool? failed,
    int? retryRevision,
    bool clearLocalPath = false,
    bool clearCacheLocalPath = false,
  }) {
    return ComicReaderImageState(
      imageUrl: imageUrl,
      imageIndex: imageIndex,
      cacheStatus: cacheStatus ?? this.cacheStatus,
      cacheKey: cacheKey ?? this.cacheKey,
      localPath: clearLocalPath ? null : (localPath ?? this.localPath),
      cacheLocalPath: clearCacheLocalPath
          ? null
          : (cacheLocalPath ?? this.cacheLocalPath),
      width: width ?? this.width,
      height: height ?? this.height,
      failed: failed ?? this.failed,
      retryRevision: retryRevision ?? this.retryRevision,
    );
  }
}

/// Repository data needed to prepare the next episode lookahead. This model
/// intentionally carries no reader widgets or preload implementation details.
class ComicAdjacentEpisodePreload {
  const ComicAdjacentEpisodePreload({
    required this.episodeId,
    required this.images,
  });

  final String episodeId;
  final List<ComicEpisodeImageItem> images;
}

class ComicReaderCacheSummary {
  const ComicReaderCacheSummary({
    required this.totalCount,
    required this.doneCount,
    required this.downloadedCount,
    required this.failedCount,
  });

  final int totalCount;
  final int doneCount;
  final int downloadedCount;
  final int failedCount;

  int get cachedCount => doneCount + downloadedCount;
}

class ComicReaderChapterEntry {
  const ComicReaderChapterEntry({
    required this.episodeId,
    required this.title,
    this.sourceTitle,
    required this.orderIndex,
    required this.sourceTid,
    required this.isCurrent,
    required this.isRead,
    this.isBookmarked = false,
  });

  final String episodeId;
  final String title;
  final String? sourceTitle;
  final int orderIndex;
  final String sourceTid;
  final bool isCurrent;
  final bool isRead;
  final bool isBookmarked;

  ComicReaderChapterEntry copyWith({bool? isRead, bool? isBookmarked}) =>
      ComicReaderChapterEntry(
        episodeId: episodeId,
        title: title,
        sourceTitle: sourceTitle,
        orderIndex: orderIndex,
        sourceTid: sourceTid,
        isCurrent: isCurrent,
        isRead: isRead ?? this.isRead,
        isBookmarked: isBookmarked ?? this.isBookmarked,
      );
}

class ComicReaderViewState {
  const ComicReaderViewState({
    required this.comicId,
    required this.episodeId,
    required this.comicTitle,
    required this.episodeTitle,
    required this.sourceTid,
    required this.images,
    required this.chapters,
    required this.currentImageIndex,
    required this.lastScrollOffset,
    required this.hasPreviousEpisode,
    required this.hasNextEpisode,
    this.isCurrentEpisodeRead = false,
    this.isBookmarked = false,
    this.failedImageCount = 0,
    this.cacheSummary = const ComicReaderCacheSummary(
      totalCount: 0,
      doneCount: 0,
      downloadedCount: 0,
      failedCount: 0,
    ),
    this.isSwitchingEpisode = false,
    this.isRefreshingEpisode = false,
    this.imageSessionRevision = 0,
    this.openAtChapterEnd = false,
    this.noticeCode,
  });

  final String comicId;
  final String episodeId;
  final String comicTitle;
  final String episodeTitle;
  final String sourceTid;
  final List<ComicReaderImageState> images;
  final List<ComicReaderChapterEntry> chapters;
  final int currentImageIndex;
  final double lastScrollOffset;
  final bool hasPreviousEpisode;
  final bool hasNextEpisode;
  final bool isCurrentEpisodeRead;
  final bool isBookmarked;
  final int failedImageCount;
  final ComicReaderCacheSummary cacheSummary;
  final bool isSwitchingEpisode;
  final bool isRefreshingEpisode;
  final int imageSessionRevision;
  final bool openAtChapterEnd;
  final ComicReaderNoticeCode? noticeCode;

  ComicReaderChapterEntry? get nextChapter {
    final currentIndex = chapters.indexWhere((chapter) => chapter.isCurrent);
    if (currentIndex < 0 || currentIndex + 1 >= chapters.length) {
      return null;
    }
    return chapters[currentIndex + 1];
  }

  ComicReaderImageState? get currentImage {
    if (images.isEmpty) {
      return null;
    }
    return images[currentImageIndex.clamp(0, images.length - 1).toInt()];
  }

  ComicReaderViewState copyWith({
    List<ComicReaderImageState>? images,
    List<ComicReaderChapterEntry>? chapters,
    int? currentImageIndex,
    double? lastScrollOffset,
    bool? hasPreviousEpisode,
    bool? hasNextEpisode,
    bool? isCurrentEpisodeRead,
    bool? isBookmarked,
    int? failedImageCount,
    ComicReaderCacheSummary? cacheSummary,
    bool? isSwitchingEpisode,
    bool? isRefreshingEpisode,
    int? imageSessionRevision,
    bool? openAtChapterEnd,
    ComicReaderNoticeCode? noticeCode,
    bool clearNotice = false,
  }) {
    return ComicReaderViewState(
      comicId: comicId,
      episodeId: episodeId,
      comicTitle: comicTitle,
      episodeTitle: episodeTitle,
      sourceTid: sourceTid,
      images: images ?? this.images,
      chapters: chapters ?? this.chapters,
      currentImageIndex: currentImageIndex ?? this.currentImageIndex,
      lastScrollOffset: lastScrollOffset ?? this.lastScrollOffset,
      hasPreviousEpisode: hasPreviousEpisode ?? this.hasPreviousEpisode,
      hasNextEpisode: hasNextEpisode ?? this.hasNextEpisode,
      isCurrentEpisodeRead: isCurrentEpisodeRead ?? this.isCurrentEpisodeRead,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      failedImageCount: failedImageCount ?? this.failedImageCount,
      cacheSummary: cacheSummary ?? this.cacheSummary,
      isSwitchingEpisode: isSwitchingEpisode ?? this.isSwitchingEpisode,
      isRefreshingEpisode: isRefreshingEpisode ?? this.isRefreshingEpisode,
      imageSessionRevision: imageSessionRevision ?? this.imageSessionRevision,
      openAtChapterEnd: openAtChapterEnd ?? this.openAtChapterEnd,
      noticeCode: clearNotice ? null : (noticeCode ?? this.noticeCode),
    );
  }
}
