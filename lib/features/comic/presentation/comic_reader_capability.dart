import 'dart:async';

import 'package:flutter/material.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/cache/domain/models/forum_image_load_spec.dart';
import 'package:y300/features/cache/domain/models/image_cache_keys.dart';
import 'package:y300/features/cache/domain/models/image_cache_models.dart';
import 'package:y300/features/cache/presentation/widgets/image_retry_placeholder.dart';
import 'package:y300/features/comic/domain/models/comic_chapter_comment_dock_preferences.dart';
import 'package:y300/features/comic/domain/models/comic_detail_models.dart';
import 'package:y300/features/comic/domain/services/comic_episode_sequence.dart';
import 'package:y300/features/comic/presentation/comic_text_resolver.dart';
import 'package:y300/features/comic/presentation/controllers/comic_reader_controller.dart';
import 'package:y300/features/comic/presentation/services/comic_reader_continuous_image_adapter.dart';
import 'package:y300/features/comic/presentation/widgets/comic_reader_chapter_comment_button.dart';
import 'package:y300/features/library_shared/domain/models/reader_corner_dock_side.dart';
import 'package:y300/features/library_shared/presentation/reader/reader.dart';
import 'package:y300/features/library_shared/presentation/reader/reader_corner_dock.dart';
import 'package:y300/features/reader_shared/domain/continuous_image/continuous_image.dart';
import 'package:y300/features/reader_shared/domain/export/reader_image_export.dart';
import 'package:y300/features/reader_shared/domain/image_session/reader_image_session.dart';
import 'package:y300/features/reader_shared/domain/reader_preferences/reader_preferences.dart';
import 'package:y300/features/reader_shared/presentation/engine/engine.dart';
import 'package:y300/features/thread/presentation/widgets/thread_detail_theme.dart';
import 'package:y300/l10n/app_localizations.dart';

/// 漫画阅读器的"专属能力"实现。
///
/// 把书签 / 原帖 / 更多 / 章节 / 缓存 / 上一话下一话 / 下一章过场卡 / 阅读进度落地
/// 全部收进本类，引擎只消费通用阅读壳。每次 build 用最新 viewState + 回调重建一个
/// 轻量实例（无内部可变状态），因此构造开销可忽略。
///
/// 设计：本类只"声明"能力（标题、动作、内容、回调），具体业务动作委托给上层注入
/// 的回调（`onShow*`/`onOpen*`），从而不持有 BuildContext，便于复用与测试。
class ComicReaderCapability extends ReaderCapability {
  ComicReaderCapability({
    required this.viewState,
    required this.preferences,
    required this.imageReferer,
    required this.controller,
    required this.l10n,
    required this.moreMenu,
    required this.onShowChapterList,
    required this.onOpenSourceThread,
    required this.onToggleBookmark,
    required this.onOpenAdjacentEpisode,
    required this.buildNextChapterTransition,
    required this.exitResult,
    this.commentTailSurface,
    this.onLastImageVisible,
    this.commentDockPreferences,
    this.onCommentDockSideChanged,
    this.onOpenComments,
    this.canOpenComments = false,
    this.buildExtraReadingSettingsCallback,
    this.diagnosticRecorder = const NoopContinuousImageDiagnosticRecorder(),
  });

  final ComicReaderViewState viewState;
  final ReaderPreferences preferences;
  @override
  final String? imageReferer;
  final ComicReaderController controller;
  final AppLocalizations l10n;
  @override
  final ContinuousImageDiagnosticRecorder diagnosticRecorder;

  @override
  ReaderKind get readerKind => ReaderKind.comic;

  @override
  bool get showsThumbnailStrip => true;

  @override
  bool get supportsPagedPageTurnEffects => true;

  @override
  ReaderImagePreparationSink get imagePreparationSink =>
      _ComicReaderImagePreparationSink(controller);

  /// “更多”锚定菜单的动作，顺序与禁用状态由菜单项自身携带。
  final List<ReaderToolbarMenuEntry> moreMenu;
  final VoidCallback onShowChapterList;
  final VoidCallback onOpenSourceThread;
  final VoidCallback onToggleBookmark;
  final void Function({required ComicEpisodeDirection direction})
  onOpenAdjacentEpisode;
  final WidgetBuilder buildNextChapterTransition;
  final ReaderTailSurface? commentTailSurface;
  final VoidCallback? onLastImageVisible;
  final ComicChapterCommentDockPreferences? commentDockPreferences;
  final Future<bool> Function(ReaderCornerDockSide)? onCommentDockSideChanged;
  final VoidCallback? onOpenComments;
  final bool canOpenComments;
  final List<Widget> Function(BuildContext)? buildExtraReadingSettingsCallback;

  @override
  ReaderTailSurface? get tailSurface => commentTailSurface;

  @override
  ReaderCornerDockSide? get floatingDockSide =>
      canOpenComments && commentDockPreferences != null
      ? commentDockPreferences!.side
      : null;

  @override
  Widget? buildFloatingDock(
    BuildContext context,
    ReaderFloatingDockContext dockContext,
  ) {
    final prefs = commentDockPreferences;
    final onOpen = onOpenComments;
    final onSideChanged = onCommentDockSideChanged;
    if (!canOpenComments ||
        prefs == null ||
        onOpen == null ||
        onSideChanged == null) {
      return null;
    }
    final visible =
        prefs.enabled &&
        dockContext.atChapterEnd &&
        !dockContext.isMenuVisible &&
        !viewState.isSwitchingEpisode &&
        !viewState.isRefreshingEpisode;
    final dockPalette = ThreadDetailNativePalette.resolve(Theme.of(context));
    return Padding(
      padding: EdgeInsets.only(bottom: dockContext.bottomClearance),
      child: ReaderCornerDock(
        side: prefs.side,
        visible: visible,
        onSideChanged: onSideChanged,
        dragHint: l10n.threadQuickScrollDragHint,
        moveLeftLabel: l10n.threadQuickScrollMoveLeft,
        moveRightLabel: l10n.threadQuickScrollMoveRight,
        saveFailedLabel: l10n.threadQuickScrollPositionSaveFailed,
        child: ComicReaderChapterCommentButton(
          visible: visible,
          onPointerDown: dockContext.cancelPendingTap,
          onPressed: onOpen,
          backgroundColor: dockPalette.cardElevated,
          foregroundColor: dockPalette.title,
        ),
        feedbackBuilder: (elevation) => ComicReaderChapterCommentButton(
          surfaceKey: const Key('comic-reader-chapter-comment-drag-feedback'),
          visible: visible,
          onPressed: onOpen,
          backgroundColor: dockPalette.cardElevated,
          foregroundColor: dockPalette.title,
          elevation: elevation,
        ),
      ),
    );
  }

  @override
  List<Widget> buildExtraReadingSettings(BuildContext context) =>
      buildExtraReadingSettingsCallback?.call(context) ?? const <Widget>[];

  @override
  final Object? exitResult;

  static const ComicReaderContinuousImageAdapter _adapter =
      ComicReaderContinuousImageAdapter();

  @override
  ReaderContent get content {
    return ReaderContent(
      ownerId: viewState.episodeId,
      initialIndex: viewState.currentImageIndex,
      initialPagedTail: viewState.openAtChapterEnd,
      sessionRevision: viewState.imageSessionRevision,
      items: _adapter.mapImages(
        episodeId: viewState.episodeId,
        images: viewState.images,
      ),
    );
  }

  @override
  double? get initialVerticalScrollOffset =>
      viewState.lastScrollOffset > 0 ? viewState.lastScrollOffset : null;

  @override
  ReaderTitleSpec titleFor(ReaderEngineContext context) {
    return ReaderTitleSpec(
      title: ComicTextResolver.workTitle(
        l10n,
        viewState.comicTitle,
        viewState.comicId,
      ),
      subtitle: ComicTextResolver.chapterTitle(
        l10n,
        viewState.episodeTitle,
        viewState.sourceTid,
      ),
    );
  }

  @override
  String? topHint(ReaderEngineContext context) => viewState.noticeCode == null
      ? null
      : ComicTextResolver.readerNotice(l10n, viewState.noticeCode!);

  @override
  List<ReaderToolbarAction> topActions(ReaderEngineContext context) {
    return [
      ReaderToolbarAction(
        id: 'bookmark',
        icon: viewState.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
        label: viewState.isBookmarked
            ? l10n.comicBookmarkRemove
            : l10n.comicBookmarkAdd,
        onPressed: onToggleBookmark,
      ),
      ReaderToolbarAction(
        id: 'open-thread',
        icon: Icons.open_in_new,
        label: l10n.comicOpenSourceThread,
        onPressed: onOpenSourceThread,
      ),
      ReaderToolbarMenuAction(
        id: 'more',
        icon: Icons.more_vert,
        label: l10n.comicMore,
        entries: moreMenu,
      ),
    ];
  }

  @override
  List<ReaderToolbarAction> bottomActions(ReaderEngineContext context) {
    return [
      ReaderToolbarAction(
        id: 'mode',
        icon: _modeIcon(preferences.readerMode),
        label: ComicTextResolver.readerMode(l10n, preferences.readerMode),
        dismissMenu: false,
        onPressed: context.actions.cycleReaderMode,
      ),
      ReaderToolbarAction(
        id: 'catalog',
        icon: Icons.format_list_bulleted,
        label: l10n.comicChapterAction,
        onPressed: onShowChapterList,
      ),
      ReaderToolbarAction(
        id: 'display',
        icon: Icons.tune,
        label: l10n.comicDisplay,
        onPressed: context.actions.openDisplaySettings,
      ),
      ReaderToolbarAction(
        id: 'export-current-image',
        icon: Icons.download_outlined,
        label: l10n.comicDownloadCurrentImage,
        onPressed: context.actions.exportCurrentImage,
      ),
    ];
  }

  @override
  ReaderImageExportMetadata? exportMetadataFor(ContinuousImageItem item) {
    return ReaderImageExportMetadata(
      baseName:
          '${viewState.comicTitle}-${viewState.episodeTitle}-${item.index + 1}',
      albumName: 'Y300',
    );
  }

  @override
  ReaderChapterNavSpec? chapterNav(ReaderEngineContext context) {
    return ReaderChapterNavSpec(
      hasPrevious: viewState.hasPreviousEpisode,
      hasNext: viewState.hasNextEpisode,
      onPrevious: () =>
          onOpenAdjacentEpisode(direction: ComicEpisodeDirection.previous),
      onNext: () =>
          onOpenAdjacentEpisode(direction: ComicEpisodeDirection.next),
      previousTooltip: viewState.hasPreviousEpisode
          ? l10n.comicPreviousEpisode
          : l10n.comicFirstEpisode,
      nextTooltip: viewState.hasNextEpisode
          ? l10n.comicNextEpisode
          : l10n.comicLastEpisode,
    );
  }

  @override
  WidgetBuilder? verticalTrailingBuilder(ReaderEngineContext context) {
    return buildNextChapterTransition;
  }

  @override
  Future<ReaderAdjacentPreloadPlan?> buildAdjacentPreloadPlan() async {
    final adjacent = await controller.prepareNextEpisodePreload();
    if (adjacent == null) {
      return null;
    }
    final images = <ReaderAdjacentPreloadImage>[];
    for (final image in adjacent.images) {
      final spec = _adjacentImageLoadSpec(image);
      if (spec == null) {
        continue;
      }
      final cacheKey = spec.cacheKey ?? spec.sourceUrl;
      images.add(
        ReaderAdjacentPreloadImage(
          itemId: '${adjacent.episodeId}:${image.imageIndex}:$cacheKey',
          imageIndex: image.imageIndex,
          spec: spec,
        ),
      );
    }
    if (images.isEmpty) {
      return null;
    }
    return ReaderAdjacentPreloadPlan(
      ownerId: adjacent.episodeId,
      images: List<ReaderAdjacentPreloadImage>.unmodifiable(images),
    );
  }

  @override
  void onImageVisible(int index) {
    unawaited(
      controller.onImageVisible(index, expectedEpisodeId: viewState.episodeId),
    );
    if (preferences.readerMode != ReaderModePreference.vertical &&
        index == viewState.images.length - 1) {
      onLastImageVisible?.call();
    }
  }

  @override
  void onScrollProgress({required int index, required double offset}) {
    controller.onScrollProgress(
      currentIndex: index,
      scrollOffset: offset,
      expectedEpisodeId: viewState.episodeId,
    );
  }

  @override
  Future<void> onSeek({required int index, required double offset}) {
    // 主动 seek（滑块/翻章）需要立即把目标页持久化，区别于滚动中的进度上报。
    return controller.jumpToImageIndex(
      index,
      scrollOffset: offset,
      expectedEpisodeId: viewState.episodeId,
    );
  }

  @override
  Future<void> onExit() => controller.onExitReader();

  @override
  void onAppPaused() => controller.onAppPaused();

  @override
  Future<void> beforeImageRetry({
    required ContinuousImageItem item,
    required int index,
  }) {
    return controller.prepareImageRetry(
      expectedEpisodeId: viewState.episodeId,
      imageIndex: index,
      imageUrl: item.url,
    );
  }

  @override
  ImageCacheRequest cacheRequestFor(ContinuousImageItem item) {
    final cacheKey = item.cacheKey.isNotEmpty
        ? item.cacheKey
        : ImageCacheKeys.comicPage(
            comicId: viewState.comicId,
            episodeId: viewState.episodeId,
            imageIndex: item.index,
          );
    return ImageCacheRequest(
      cacheKey: cacheKey,
      sourceUrl: item.url,
      ownerType: ImageCacheOwnerType.comic,
      ownerId: viewState.comicId,
      role: ImageCacheRole.comicPage,
      episodeId: viewState.episodeId,
      imageIndex: item.index,
      retentionClass: ImageRetentionClass.recentReader,
    );
  }

  @override
  String? initialLocalPathFor(ContinuousImageItem item) {
    return _imageForIndex(item.index)?.effectiveLocalPath;
  }

  @override
  Widget buildThumbnailStrip(
    BuildContext context,
    ReaderThumbnailStripSpec spec,
  ) {
    return ReaderThumbnailStrip(
      key: ValueKey<String>('comic-reader-thumbnail-strip-${spec.ownerId}'),
      spec: spec,
      imageBuilder: _buildThumbnailImage,
    );
  }

  Widget _buildThumbnailImage(
    BuildContext context,
    ReaderThumbnailImageSpec spec,
  ) {
    final pageNumber = spec.index + 1;
    final placeholder = _ComicReaderThumbnailPlaceholder(
      pageNumber: pageNumber,
      preview: spec.preview,
    );
    final image = _imageForIndex(spec.index);
    if (image == null) {
      return placeholder;
    }
    return ReaderSessionImage(
      sessionBinding: spec.sessionBinding,
      cacheRequest: cacheRequestFor(spec.item),
      fit: spec.preview ? BoxFit.contain : BoxFit.cover,
      expectedDisplaySize: spec.expectedDisplaySize,
      placeholder: placeholder,
      errorPlaceholder: _ComicReaderThumbnailPlaceholder(
        pageNumber: pageNumber,
        preview: spec.preview,
        failed: true,
      ),
      imageReferer: imageReferer,
      retryToken: Object.hash(
        viewState.imageSessionRevision,
        image.retryRevision,
      ),
      syncSessionDisplayState: false,
      // 缩略图与预览不回报尺寸或失败，避免影响正文进度与已读判定。
    );
  }

  @override
  ForumImageLoadSpec? imageLoadSpecFor(ContinuousImageItem item) {
    final uri = Uri.tryParse(item.url.trim());
    if (uri == null) {
      return null;
    }
    final request = cacheRequestFor(item);
    return ForumImageLoadSpec(
      kind: ForumImageKind.comicReaderPage,
      url: uri,
      ownerId: viewState.comicId,
      ownerType: ImageCacheOwnerType.comic,
      episodeId: viewState.episodeId,
      imageIndex: item.index,
      cacheKey: request.cacheKey,
      retentionClass: ImageRetentionClass.recentReader,
      htmlWidth: item.knownWidth?.toDouble(),
      htmlHeight: item.knownHeight?.toDouble(),
      allowReaderOpen: true,
    );
  }

  ForumImageLoadSpec? _adjacentImageLoadSpec(ComicEpisodeImageItem image) {
    final sourceUrl = image.effectiveSourceUrl.trim();
    final uri = Uri.tryParse(sourceUrl);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return null;
    }
    final cacheKey = image.stableCacheKey?.trim();
    return ForumImageLoadSpec(
      kind: ForumImageKind.comicReaderPage,
      url: uri,
      ownerId: viewState.comicId,
      ownerType: ImageCacheOwnerType.comic,
      episodeId: image.episodeId,
      imageIndex: image.imageIndex,
      cacheKey: cacheKey == null || cacheKey.isEmpty
          ? ImageCacheKeys.comicPage(
              comicId: viewState.comicId,
              episodeId: image.episodeId,
              imageIndex: image.imageIndex,
            )
          : cacheKey,
      retentionClass: ImageRetentionClass.recentReader,
      htmlWidth: image.width?.toDouble(),
      htmlHeight: image.height?.toDouble(),
      allowReaderOpen: true,
    );
  }

  @override
  Widget buildImageContent(BuildContext context, ReaderImageBuildSpec spec) {
    final image = _imageForIndex(spec.index);
    if (image == null) {
      return const SizedBox.shrink();
    }
    final imageUrl = image.imageUrl;
    final retryPlaceholder = ImageRetryPlaceholder(
      onRetry: spec.onRetry,
      retryButtonKey: ValueKey<String>('comic-reader-retry-$imageUrl'),
    );
    return ReaderSessionImage(
      sessionBinding: spec.sessionBinding,
      cacheRequest: cacheRequestFor(spec.item),
      fit: spec.fit,
      expectedDisplaySize: spec.expectedDisplaySize,
      width: spec.paged ? null : double.infinity,
      placeholder: _ComicReaderImagePlaceholder(paged: spec.paged),
      errorPlaceholder: _canvasForeground(context, retryPlaceholder),
      retryToken: Object.hash(
        viewState.imageSessionRevision,
        image.retryRevision,
      ),
      imageReferer: imageReferer,
      loadingIndicatorColor: spec.loadingIndicatorColor,
      onImageResolved: (size) {
        spec.onDimensionsResolved(size);
        controller.onImageResolved(
          imageIndex: spec.index,
          imageUrl: imageUrl,
          width: size.width.round(),
          height: size.height.round(),
          expectedEpisodeId: viewState.episodeId,
        );
      },
      onImageFailed: () => controller.onImageDisplayFailed(
        imageIndex: spec.index,
        imageUrl: imageUrl,
        expectedEpisodeId: viewState.episodeId,
      ),
    );
  }

  /// 失败占位沿用共享组件，按实际阅读画布亮度覆盖可读前景。
  Widget _canvasForeground(BuildContext context, Widget child) {
    final theme = Theme.of(context);
    final canvasBackground = resolveReaderBackground(
      themeSurface: theme.colorScheme.surface,
      background: preferences.background,
      readerMode: preferences.readerMode,
      eInkMode: EInkModeScope.of(context),
    );
    final isDarkCanvas =
        ThemeData.estimateBrightnessForColor(canvasBackground) ==
        Brightness.dark;
    final primary = isDarkCanvas ? Colors.white : Colors.black87;
    final secondary = isDarkCanvas ? Colors.white70 : Colors.black54;
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          primary: primary,
          onSurfaceVariant: secondary,
        ),
        textTheme: theme.textTheme.apply(
          bodyColor: secondary,
          displayColor: secondary,
        ),
      ),
      child: child,
    );
  }

  ComicReaderImageState? _imageForIndex(int index) {
    if (index < 0 || index >= viewState.images.length) {
      return null;
    }
    return viewState.images[index];
  }

  IconData _modeIcon(ReaderModePreference mode) {
    switch (mode) {
      case ReaderModePreference.vertical:
        return Icons.view_stream_outlined;
      case ReaderModePreference.ltr:
        return Icons.swipe_left_outlined;
      case ReaderModePreference.rtl:
        return Icons.swipe_right_outlined;
    }
  }
}

class _ComicReaderImagePreparationSink implements ReaderImagePreparationSink {
  const _ComicReaderImagePreparationSink(this.controller);

  final ComicReaderController controller;

  @override
  Future<void> record(ReaderImagePreparationRecord record) {
    return controller.recordPreparedReaderImage(record);
  }
}

class _ComicReaderImagePlaceholder extends StatelessWidget {
  const _ComicReaderImagePlaceholder({required this.paged});

  final bool paged;

  @override
  Widget build(BuildContext context) {
    if (paged) {
      return const SizedBox.shrink();
    }
    final chromePalette = const ReaderChromePaletteResolver().resolve(
      Theme.of(context),
    );
    return ColoredBox(
      color: chromePalette.imageLoadingPlaceholderBackground,
      child: const SizedBox.shrink(),
    );
  }
}

/// 缩略图/预览的加载与失败占位：保留逻辑页码，不改变序号或触发正文状态。
class _ComicReaderThumbnailPlaceholder extends StatelessWidget {
  const _ComicReaderThumbnailPlaceholder({
    required this.pageNumber,
    required this.preview,
    this.failed = false,
  });

  final int pageNumber;
  final bool preview;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final palette = const ReaderChromePaletteResolver().resolve(
      Theme.of(context),
    );
    return ColoredBox(
      color: failed
          ? palette.progressTrackBackground
          : palette.imageLoadingPlaceholderBackground,
      child: Center(
        child: Text(
          '$pageNumber',
          maxLines: 1,
          style: TextStyle(
            color: palette.onChromeVariant,
            fontSize: preview ? 20 : 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
