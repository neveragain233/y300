import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/features/comic/domain/models/comic_comment_models.dart';
import 'package:y300/features/comic/presentation/comic_comment_body_projector.dart';
import 'package:y300/features/comic/presentation/comic_comment_content_projection.dart';
import 'package:y300/features/comic/presentation/comic_comment_presentation_store.dart';
import 'package:y300/features/comic/presentation/controllers/comic_comment_content_projection_controller.dart';
import 'package:y300/features/comic/presentation/controllers/comic_comment_interaction_controller.dart';
import 'package:y300/features/comic/presentation/controllers/comic_comment_session_controller.dart';
import 'package:y300/features/comic/presentation/providers/comic_comment_providers.dart';
import 'package:y300/features/comic/presentation/widgets/comic_comment_action_bar.dart';
import 'package:y300/features/comic/presentation/widgets/comic_comment_card.dart';
import 'package:y300/features/comic/presentation/widgets/comic_comment_list_surface.dart';
import 'package:y300/features/comic/presentation/widgets/comic_comment_surface.dart';
import 'package:y300/features/thread/presentation/widgets/thread_detail_theme.dart';
import 'package:y300/features/thread/presentation/widgets/thread_post_render_context.dart';
import 'package:y300/l10n/app_localizations.dart';

/// 独立漫画章尾评论页的返回结果。
enum ComicCommentPageResult { openNextEpisode }

/// 独立的漫画章节评论页面。
///
/// 通过推送独立路由与阅读器隔离开：顶层路由内的 [EInkScrollPager] 合法接管
/// 硬件翻页键与角标，退出路由时交还阅读器，彻底避免与阅读翻页链路冲突。
class ComicCommentPage extends ConsumerStatefulWidget {
  const ComicCommentPage({
    super.key,
    required this.sessionKey,
    required this.episodeTitle,
    required this.chapterImageUrls,
    required this.imageReferer,
    required this.hasNextEpisode,
    this.onOpenSourceThread,
  });

  final ComicCommentSessionKey sessionKey;
  final String episodeTitle;
  final List<String> chapterImageUrls;
  final String? imageReferer;
  final bool hasNextEpisode;
  final VoidCallback? onOpenSourceThread;

  @override
  ConsumerState<ComicCommentPage> createState() => _ComicCommentPageState();
}

class _ComicCommentPageState extends ConsumerState<ComicCommentPage> {
  ComicCommentPresentationStore _presentation = ComicCommentPresentationStore();
  int _presentationGeneration = 0;
  late ComicCommentBodyProjector _bodyProjector;
  ComicCommentContentProjection? _bodyProjectionSource;
  ComicCommentContentProjection? _bodyProjection;
  ThreadPostRenderContext? _renderContext;
  Object? _renderContextIdentity;
  ComicCommentInteractionController? _activeInteractionController;
  bool _initialLoadRequested = false;

  @override
  void initState() {
    super.initState();
    _bodyProjector = ComicCommentBodyProjector(widget.chapterImageUrls);
    _presentation.imageViewport.setActive(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = ref.read(
        comicCommentSessionControllerProvider(widget.sessionKey),
      );
      _presentationGeneration = session.generation;
      if (!_initialLoadRequested &&
          (!session.state.isExpanded || session.state.result == null)) {
        _initialLoadRequested = true;
        unawaited(session.load());
      }
      final interaction = ref.read(
        comicCommentInteractionControllerProvider(widget.sessionKey),
      );
      _activeInteractionController = interaction;
      interaction.setVisible(true);
    });
  }

  @override
  void didUpdateWidget(covariant ComicCommentPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chapterImageUrls != widget.chapterImageUrls) {
      _bodyProjector = ComicCommentBodyProjector(widget.chapterImageUrls);
      _bodyProjectionSource = null;
      _bodyProjection = null;
    }
  }

  @override
  void dispose() {
    _activeInteractionController?.setVisible(false);
    _presentation.imageViewport.setActive(false);
    _presentation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(
      comicCommentSessionControllerProvider(widget.sessionKey),
    );
    final projectionController = ref.watch(
      comicCommentContentProjectionControllerProvider(widget.sessionKey),
    );
    final interactionController = ref.watch(
      comicCommentInteractionControllerProvider(widget.sessionKey),
    );
    final episodeTitle = widget.episodeTitle.trim();

    return Scaffold(
      key: const Key('comic-comment-page'),
      appBar: AppBar(
        title: episodeTitle.isEmpty
            ? Text(l10n.comicComment)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.comicComment),
                  Text(
                    episodeTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
        actions: [
          if (widget.onOpenSourceThread != null)
            IconButton(
              key: const Key('comic-comment-page-open-thread'),
              icon: const Icon(Icons.open_in_new),
              tooltip: l10n.comicOpenSourceThread,
              onPressed: () {
                ComicCommentSelectionCoordinator.forController(
                  interactionController,
                ).dismissActive();
                widget.onOpenSourceThread!();
              },
            ),
          if (widget.hasNextEpisode)
            IconButton(
              key: const Key('comic-comment-page-next-episode'),
              icon: const Icon(Icons.skip_next),
              tooltip: l10n.comicNextEpisode,
              onPressed: () {
                ComicCommentSelectionCoordinator.forController(
                  interactionController,
                ).dismissActive();
                Navigator.of(context)
                    .pop(ComicCommentPageResult.openNextEpisode);
              },
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([session, projectionController]),
        builder: (context, _) {
          _syncPresentationGeneration(session);
          final state = session.state;
          final result = state.result;
          if (!state.isExpanded || state.isLoading || result == null) {
            return const ComicCommentFeedbackSurface(
              key: Key('comic-comment-page-loading'),
              kind: ComicCommentFeedbackKind.loading,
            );
          }
          return ComicCommentListSurface(
            key: ValueKey(_presentation),
            presentationStore: _presentation,
            sourceTid: widget.sessionKey.sourceTid,
            interactionController: interactionController,
            projection: _projectionFor(projectionController, result),
            imageReferer: widget.imageReferer,
            enableEInkScrollPager: true,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            onRetry: () => unawaited(
              state.result == null ? session.load() : session.retry(),
            ),
            onLoadMore: state.isRefreshing || state.isLoadingMore
                ? null
                : session.loadMore,
            appendError:
                state.appendError ??
                (state.refreshFailed
                    ? ComicCommentLoadErrorCode.pageUnavailable
                    : null),
            renderContext: _renderContextFor(context),
          );
        },
      ),
      bottomNavigationBar: ComicCommentActionBar(
        controller: interactionController,
        session: session,
      ),
    );
  }

  void _syncPresentationGeneration(ComicCommentSessionController session) {
    if (_presentationGeneration != session.generation) {
      _presentationGeneration = session.generation;
      _presentation.imageViewport.setActive(false);
      _presentation.dispose();
      _presentation = ComicCommentPresentationStore()
        ..imageViewport.setActive(true);
      _renderContext = null;
      _bodyProjectionSource = null;
      _bodyProjection = null;
    }
    if (session.state.result == null) {
      _bodyProjectionSource = null;
      _bodyProjection = null;
    }
  }

  ComicCommentContentProjection _projectionFor(
    ComicCommentContentProjectionController projectionController,
    ComicCommentLoadResult result,
  ) {
    final source = projectionController.projectionFor(result);
    if (!identical(source, _bodyProjectionSource)) {
      _bodyProjectionSource = source;
      _bodyProjection = _bodyProjector.project(source);
      _presentation.synchronize(_bodyProjection!);
    }
    return _bodyProjection!;
  }

  ThreadPostRenderContext _renderContextFor(BuildContext context) {
    final palette = ThreadDetailNativePalette.resolve(Theme.of(context));
    final identity = (
      sourceTid: widget.sessionKey.sourceTid.trim(),
      imageReferer: widget.imageReferer,
      brightness: Theme.of(context).brightness,
      background: palette.background.toARGB32(),
      card: palette.card.toARGB32(),
      bodyText: palette.bodyText.toARGB32(),
      accent: palette.accent.toARGB32(),
    );
    if (_renderContextIdentity != identity || _renderContext == null) {
      final presentation = _presentation;
      _renderContextIdentity = identity;
      _renderContext = ThreadPostRenderContext(
        palette: palette,
        imageReferer: widget.imageReferer,
        bodyPresentationFor: (post) => presentation.forRenderedPost(post)?.body,
        imageViewportCoordinator: presentation.imageViewport,
        imageFallbackAspectRatioFor: (post, _, request) => presentation
            .forRenderedPost(post)
            ?.imageAspectRatio(request.cacheKey),
        onBlockImageResolved: (post, _, request, size) => presentation
            .forRenderedPost(post)
            ?.recordImageSize(request.cacheKey, size),
        renderOwnerFor: (post) => ThreadPostRenderContext.commentRenderOwner(
          sourceTid: widget.sessionKey.sourceTid,
          pid: post.pid,
        ),
      );
    }
    return _renderContext!;
  }
}
