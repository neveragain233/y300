import 'package:y300/shared/widgets/network_content_reveal.dart';
import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
import 'package:y300/shared/widgets/app_toolbar_actions.dart';
import 'package:y300/shared/widgets/app_status_views.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/network/yamibo_forum_source.dart';
import 'package:y300/app/navigation/adaptive_detail_host.dart';
import 'package:y300/app/navigation/main_shell_bottom_inset.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/features/composer_shared/presentation/services/read_access_feedback.dart';
import 'package:y300/features/blacklist/application/blacklist_sync_controller.dart';
import 'package:y300/features/blacklist/application/blacklist_display_preferences_controller.dart';
import 'package:y300/features/content_filter/application/blocked_keywords_controller.dart';
import 'package:y300/features/content_filter/application/blocked_threads_controller.dart';
import 'package:y300/features/content_filter/application/content_filter_exemptions.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/app/localization/app_server_content_conversion_provider.dart';
import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';
import 'package:y300/features/forum/data/services/forum_favorite_action_service.dart';
import 'package:y300/features/forum/data/providers/forum_display_repository_providers.dart';
import 'package:y300/features/forum/presentation/forum_content_projection_providers.dart';
import 'package:y300/features/forum/presentation/forum_display_content_projection.dart';
import 'package:y300/features/forum/presentation/forum_display_content_projector.dart';
import 'package:y300/features/forum/presentation/forum_display_controller.dart';
import 'package:y300/features/forum/presentation/forum_display_state.dart';
import 'package:y300/features/forum/presentation/forum_text_resolver.dart';
import 'package:y300/features/forum/presentation/widgets/forum_display_theme.dart';
import 'package:y300/features/forum/presentation/widgets/forum_display_widgets.dart';
import 'package:y300/features/posting/domain/models/posting_target.dart';
import 'package:y300/features/posting/presentation/posting_composer_route.dart';
import 'package:y300/features/search/presentation/forum_search_page.dart';
import 'package:y300/features/thread/presentation/thread_detail_page.dart';
import 'package:y300/shared/widgets/forum_pull_to_refresh.dart';
import 'package:y300/features/reader_shared/domain/rich_text/text_conversion/text_conversion_mode.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_popup_menu.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';

class ForumDisplayPage extends ConsumerStatefulWidget {
  const ForumDisplayPage({
    super.key,
    required this.fid,
    this.title = '',
    this.initialPage = 1,
    this.initialUrl,
    this.isSubForum = false,
  });

  final String fid;
  final String title;
  final int initialPage;
  final String? initialUrl;
  final bool isSubForum;

  @override
  ConsumerState<ForumDisplayPage> createState() => _ForumDisplayPageState();
}

class _ForumDisplayPageState extends ConsumerState<ForumDisplayPage> {
  static const String _createThreadAction = 'create-thread';
  static const String _refreshPageAction = 'refresh-page';
  static const String _favoriteAction = 'favorite-forum';
  static const String _unfavoriteAction = 'unfavorite-forum';

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _filterAnchorKey = GlobalKey();
  final GlobalKey _headImageKey = GlobalKey();
  double? _lastKnownHeadImageExtent;
  bool _isFavoriteMutationLoading = false;
  int _filterReturnGeneration = 0;
  bool _isReturningToFilter = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) {
      _cancelFilterReturn();
    }
  }

  @override
  void dispose() {
    _filterReturnGeneration++;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final args = ForumDisplayArgs(
      fid: widget.fid,
      title: widget.title,
      initialPage: widget.initialPage,
      initialUrl: widget.initialUrl,
    );
    final asyncState = ref.watch(forumDisplayControllerProvider(args));
    final controller = ref.read(forumDisplayControllerProvider(args).notifier);
    ref.listen<AsyncValue<ForumDisplayPageState>>(
      forumDisplayControllerProvider(args),
      (previous, next) {
        final nextState = next.value;
        final nextFailure = nextState?.failure;
        if (nextState == null ||
            nextFailure == null ||
            identical(nextFailure, previous?.value?.failure)) {
          return;
        }
        // Full-screen error view already renders when no board content remains.
        if (nextState.threads.isEmpty && nextState.capabilities == null) {
          return;
        }
        showTransientSnackBar(
          context,
          ForumTextResolver.displayFailure(l10n, nextFailure),
          snackBarKey: const Key('forum-display-page-load-failed'),
        );
      },
    );
    final state =
        asyncState.value ??
        ForumDisplayPageState.initial(fid: widget.fid, title: widget.title);
    final hasHeadImage = state.headImageUrl?.trim().isNotEmpty == true;
    if (!hasHeadImage) {
      _lastKnownHeadImageExtent = null;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _captureHeadImageExtent();
      });
    }
    final theme = Theme.of(context);
    final palette = ForumDisplayThemePalette.resolve(theme);
    // 数据源在列表加载前已知晓搜索支持；后续读取可能收紧权限。
    final sourceCapabilities = ref
        .watch(forumDisplayRepositoryProvider)
        .capabilities;
    final searchFid =
        sourceCapabilities.supports(ForumDisplayCapability.searchEntry) &&
            (state.capabilities?.supports(ForumDisplayCapability.searchEntry) ??
                true)
        ? _searchFidFor(state)
        : null;
    final mode = ref.watch(appServerContentConversionModeProvider);
    final blockedThreadIds = ref.watch(blockedThreadIdsProvider);
    final blacklistedUserIds = ref.watch(blacklistedUserIdsProvider);
    final hideBlacklistedThreads = ref.watch(hideBlacklistedThreadsProvider);
    final keywordRules = ref.watch(keywordFilterRulesProvider);
    final isExemptSubForum =
        widget.isSubForum ||
        ref.watch(exemptSubForumIdsProvider).contains(widget.fid.trim());
    final projection = _projectionOrRaw(
      state,
      mode: mode,
      candidate: ref
          .watch(forumDisplayContentProjectionProvider(args))
          .asData
          ?.value,
    );

    return Scaffold(
      backgroundColor: palette.background,
      // 顶栏外壳、返回键与动作胶囊沿用压入页公共实现；标题保持两行。
      appBar: AppPageAppBar(
        scrollToTop: true,
        leading:
            adaptiveDetailBackButton(context) ??
            (widget.initialUrl != null ? const AppToolbarBackButton() : null),
        titleSpacing: 0,
        titleWidget: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: NavigationToolbar.kMiddleSpacing,
          ),
          child: _ForumDisplayAppBarTitle(
            key: ValueKey((
              ref.watch(yamiboForumSourceScopeProvider),
              widget.fid,
            )),
            projection: projection,
            statisticsReady:
                !asyncState.isLoading &&
                !asyncState.hasError &&
                asyncState.hasValue &&
                state.failure == null &&
                state.errorMessage == null,
          ),
        ),
        actions: [
          if (searchFid != null)
            IconButton(
              key: const Key('forum-display-search-button'),
              tooltip: l10n.forumDisplaySearch,
              onPressed: () => _openSearch(context, searchFid),
              icon: const Icon(Icons.search),
            ),
          AppPopupMenuButton<String>(
            key: const Key('forum-display-more-button'),
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              unawaited(
                _handleMoreMenuSelected(context, state, controller, value),
              );
            },
            itemBuilder: (context) => _buildMoreMenuItems(
              context,
              state,
              isLoading: asyncState.isLoading,
            ),
          ),
        ],
      ),
      body: NetworkContentReveal(
        identity: (ref.watch(yamiboForumSourceScopeProvider), widget.fid),
        isLoading: asyncState.isLoading && state.threads.isEmpty,
        hasContent:
            state.threads.isNotEmpty ||
            (!asyncState.isLoading &&
                !asyncState.hasError &&
                state.failure == null &&
                state.errorMessage == null),
        preferFadeIn: switch (state.readMetadata?.origin) {
          DataReadOrigin.network ||
          DataReadOrigin.cachedDocumentFallback ||
          DataReadOrigin.mixed => true,
          _ => false,
        },
        child: (asyncState.isLoading && state.threads.isEmpty)
            ? AppLoadingState(
                key: const Key('forum-display-loading'),
                label: l10n.commonLoading,
                indicatorDelay: const Duration(milliseconds: 180),
              )
            : (state.failure != null || state.errorMessage != null) &&
                  state.threads.isEmpty &&
                  state.capabilities == null
            ? AppErrorState(
                message: state.failure == null
                    ? ForumTextResolver.legacyDisplayFailure(
                        l10n,
                        state.errorMessage,
                      )
                    : ForumTextResolver.displayFailure(l10n, state.failure!),
                retryLabel: l10n.commonRetry,
                retryKey: const Key('forum-display-retry-button'),
                onRetry: () => controller.refresh(forceNetwork: true),
              )
            : ForumPullToRefresh(
                onRefresh: () => controller.refresh(forceNetwork: true),
                child: EInkScrollPager(
                  controller: _scrollController,
                  cornerPadding: EdgeInsets.only(
                    right: 12,
                    bottom: 16 + mainShellBottomScrollInset(context),
                  ),
                  edgeTopInset: 56,
                  edgeBottomInset: mainShellBottomScrollInset(context),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _handleScrollNotification,
                    child: ForumDisplayContent(
                      projection: projection,
                      blockedThreadIds: blockedThreadIds,
                      blacklistedUserIds: hideBlacklistedThreads
                          ? blacklistedUserIds
                          : const <String>{},
                      keywordFilterRules: keywordRules,
                      exemptFromContentFilter: isExemptSubForum,
                      scrollController: _scrollController,
                      filterAnchorKey: _filterAnchorKey,
                      headImageKey: _headImageKey,
                      onLoadMore: () =>
                          _runAndReturnToFilter(args, controller.loadMore),
                      onLoadPrevious: () => _runAndReturnToFilter(
                        args,
                        controller.loadPreviousPage,
                      ),
                      onSelectPage: (page) => _runAndReturnToFilter(
                        args,
                        () => controller.loadPageNumber(page),
                      ),
                      onOpenFilter: (item) => _runAndReturnToFilter(
                        args,
                        () => controller.openFilter(item),
                      ),
                      onOpenThreadTag: (thread) =>
                          _openThreadTag(context, thread),
                      onOpenThread: (thread) => _openThread(
                        context,
                        state,
                        thread,
                        exemptSubForum: isExemptSubForum,
                      ),
                      onOpenRevealedThread: (thread) => _openThread(
                        context,
                        state,
                        thread,
                        bypassKeywordThreadGate: true,
                        exemptSubForum: isExemptSubForum,
                      ),
                      onOpenTopEntry: (entry) =>
                          _openTopEntry(context, state, entry),
                      onOpenSubForum: (subForum) =>
                          _openSubForum(context, subForum),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  void _openThreadTag(BuildContext context, ForumThreadSummary thread) {
    final url = thread.sourceTagUrl?.trim();
    if (url == null || url.isEmpty) return;
    final isExemptSubForum =
        widget.isSubForum ||
        ref.read(exemptSubForumIdsProvider).contains(widget.fid.trim());
    // 分类页持有独立查询，返回时保留来源板块的列表和滚动位置。
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ForumDisplayPage(
          fid: widget.fid,
          title: thread.sourceTagName ?? widget.title,
          initialUrl: url,
          isSubForum: isExemptSubForum,
        ),
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildMoreMenuItems(
    BuildContext context,
    ForumDisplayPageState state, {
    required bool isLoading,
  }) {
    final l10n = AppLocalizations.of(context);
    final items = <PopupMenuEntry<String>>[
      AppPopupMenuItem<String>(
        key: const Key('forum-display-home-action'),
        value: 'forum-home',
        label: l10n.forumHomeTitle,
        icon: const Icon(Icons.home_outlined),
      ),
      AppPopupMenuItem<String>(
        key: const Key('forum-display-refresh-action'),
        value: _refreshPageAction,
        label: l10n.forumRefreshPage,
        icon: const Icon(Icons.refresh),
      ),
    ];
    if (!state.supports(ForumDisplayCapability.favoriteState)) {
      // Unsupported and unknown capabilities fail closed without suggesting
      // that an empty server field is a transient loading state.
    } else if (_isFavoriteMutationLoading || isLoading) {
      items.add(
        AppPopupMenuItem<String>(
          key: const Key('forum-display-favorite-loading-action'),
          enabled: false,
          value: 'favorite-loading',
          label: l10n.forumProcessing,
          icon: const Icon(Icons.hourglass_empty),
        ),
      );
    } else if (state.favoriteAction == ForumDisplayFavoriteAction.unknown) {
      items.add(
        AppPopupMenuItem<String>(
          key: const Key('forum-display-favorite-unavailable-action'),
          enabled: false,
          value: 'favorite-unavailable',
          label: l10n.forumProcessing,
          icon: const Icon(Icons.hourglass_empty),
        ),
      );
    } else {
      switch (state.favoriteAction) {
        case ForumDisplayFavoriteAction.favorite:
          items.add(
            AppPopupMenuItem<String>(
              key: const Key('forum-display-favorite-action'),
              value: _favoriteAction,
              label: l10n.forumFavoriteForum,
              icon: const Icon(Icons.star_border),
            ),
          );
        case ForumDisplayFavoriteAction.unfavorite:
          items.add(
            AppPopupMenuItem<String>(
              key: const Key('forum-display-unfavorite-action'),
              value: _unfavoriteAction,
              label: l10n.forumUnfavoriteForum,
              icon: const Icon(Icons.star),
            ),
          );
        case ForumDisplayFavoriteAction.unknown:
          break;
      }
    }
    if (state.supports(ForumDisplayCapability.postingEntry)) {
      items.add(
        AppPopupMenuItem<String>(
          key: const Key('forum-display-compose-action'),
          value: _createThreadAction,
          label: l10n.forumDisplayCreateThread,
          icon: const Icon(Icons.edit_outlined),
        ),
      );
    }
    return items;
  }

  Future<void> _handleMoreMenuSelected(
    BuildContext context,
    ForumDisplayPageState state,
    ForumDisplayController controller,
    String action,
  ) async {
    switch (action) {
      case 'forum-home':
        await returnToAdaptiveRoot(context);
        return;
      case _createThreadAction:
        _openComposer(context, state);
        return;
      case _refreshPageAction:
        await controller.refresh(forceNetwork: true);
        return;
      case _favoriteAction:
        await _applyFavoriteAction(
          context,
          state,
          controller,
          ForumDisplayFavoriteAction.favorite,
        );
        return;
      case _unfavoriteAction:
        await _applyFavoriteAction(
          context,
          state,
          controller,
          ForumDisplayFavoriteAction.unfavorite,
        );
        return;
    }
  }

  Future<void> _applyFavoriteAction(
    BuildContext context,
    ForumDisplayPageState state,
    ForumDisplayController controller,
    ForumDisplayFavoriteAction action,
  ) async {
    if (_isFavoriteMutationLoading || state.favoriteAction != action) {
      return;
    }
    setState(() {
      _isFavoriteMutationLoading = true;
    });
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final feedbackStyle = TransientFeedbackStyle.capture(context);
    final result = await ref
        .read(forumFavoriteActionServiceProvider)
        .apply(fid: state.fid, action: action);
    if (!mounted) {
      return;
    }
    setState(() {
      _isFavoriteMutationLoading = false;
    });
    if (result case DataCommandApplied<ForumFavoriteReceipt>()) {
      showTransientSnackBarWithMessenger(
        messenger,
        feedbackStyle,
        action == ForumDisplayFavoriteAction.favorite
            ? l10n.forumFavoriteSuccess
            : l10n.forumUnfavoriteSuccess,
      );
      await controller.refresh(forceNetwork: true);
      return;
    }
    showTransientSnackBarWithMessenger(
      messenger,
      feedbackStyle,
      ForumTextResolver.favoriteActionFailure(l10n, result),
    );
  }

  ForumDisplayContentProjection _projectionOrRaw(
    ForumDisplayPageState source, {
    required TextConversionMode mode,
    required ForumDisplayContentProjection? candidate,
  }) {
    final revision = ForumDisplayContentProjector.sourceRevisionFor(source);
    if (candidate != null &&
        candidate.mode == mode &&
        candidate.sourceRevision == revision) {
      return candidate;
    }
    return ForumDisplayContentProjection.raw(source, mode: mode);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth == 0 &&
        notification is UserScrollNotification &&
        notification.direction != ScrollDirection.idle) {
      _cancelFilterReturn(stopAnimation: false);
    }
    return false;
  }

  void _cancelFilterReturn({bool stopAnimation = true}) {
    _filterReturnGeneration++;
    final wasReturning = _isReturningToFilter;
    _isReturningToFilter = false;
    if (stopAnimation && wasReturning && _scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.pixels);
    }
  }

  Future<void> _runAndReturnToFilter(
    ForumDisplayArgs args,
    FutureOr<void> Function() action,
  ) async {
    final previousState = ref.read(forumDisplayControllerProvider(args)).value;
    _cancelFilterReturn();
    final generation = _filterReturnGeneration;
    await action();
    if (!mounted ||
        generation != _filterReturnGeneration ||
        ModalRoute.isCurrentOf(context) == false) {
      return;
    }
    final nextState = ref.read(forumDisplayControllerProvider(args)).value;
    if (nextState == null ||
        nextState.failure != null ||
        nextState.errorMessage != null) {
      return;
    }
    if (previousState != null &&
        nextState.currentPage == previousState.currentPage &&
        mapEquals(
          nextState.query.toRequestParameters(),
          previousState.query.toRequestParameters(),
        )) {
      return;
    }
    await _scrollToFilterStart(generation);
  }

  Future<void> _scrollToFilterStart(int generation) async {
    if (!mounted || generation != _filterReturnGeneration) {
      return;
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted ||
        generation != _filterReturnGeneration ||
        ModalRoute.isCurrentOf(context) == false ||
        !_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;
    final target = _filterStartScrollOffset(position);
    final clampedTarget = target
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if ((position.pixels - clampedTarget).abs() < 0.5) {
      return;
    }
    if (AppMotion.reduceMotion(context)) {
      _scrollController.jumpTo(clampedTarget);
      return;
    }
    _isReturningToFilter = true;
    try {
      await _scrollController.animateTo(
        clampedTarget,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    } finally {
      if (generation == _filterReturnGeneration) {
        _isReturningToFilter = false;
      }
    }
  }

  double _filterStartScrollOffset(ScrollPosition position) {
    final headImageContext = _headImageKey.currentContext;
    if (headImageContext == null) {
      return position.minScrollExtent;
    }

    final headImageRenderObject = headImageContext.findRenderObject();
    if (headImageRenderObject is RenderBox && headImageRenderObject.hasSize) {
      final extent = _cacheHeadImageExtent(headImageRenderObject);
      if (extent != null) {
        return extent;
      }
    }

    if (_lastKnownHeadImageExtent != null) {
      return _lastKnownHeadImageExtent!;
    }

    return _filterScrollOffset() ?? position.minScrollExtent;
  }

  void _captureHeadImageExtent() {
    if (!mounted) {
      return;
    }
    final renderObject = _headImageKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      _cacheHeadImageExtent(renderObject);
    }
  }

  double? _cacheHeadImageExtent(RenderBox renderObject) {
    final extent = renderObject.size.height;
    if (extent <= 0) {
      return null;
    }
    _lastKnownHeadImageExtent = extent;
    return extent;
  }

  double? _filterScrollOffset() {
    final anchorContext = _filterAnchorKey.currentContext;
    final renderObject = anchorContext?.findRenderObject();
    if (renderObject == null ||
        !renderObject.attached ||
        !_scrollController.hasClients) {
      return null;
    }
    final viewport = RenderAbstractViewport.maybeOf(renderObject);
    return viewport?.getOffsetToReveal(renderObject, 0).offset;
  }

  String? _searchFidFor(ForumDisplayPageState state) {
    final stateFid = state.fid.trim();
    if (stateFid.isNotEmpty) {
      return stateFid;
    }
    final widgetFid = widget.fid.trim();
    return widgetFid.isEmpty ? null : widgetFid;
  }

  void _openSearch(BuildContext context, String fid) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ForumSearchPage(scope: ForumSearchScope.currentForum, forumId: fid),
      ),
    );
  }

  void _openThread(
    BuildContext context,
    ForumDisplayPageState state,
    ForumThreadSummary thread, {
    bool bypassKeywordThreadGate = false,
    bool exemptSubForum = false,
  }) {
    openAdaptiveDetail(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ThreadDetailPage(
          tid: thread.tid,
          subject: thread.subject,
          initialForumName: _forumNameForThreadDetail(state),
          bypassKeywordThreadGate: bypassKeywordThreadGate,
          exemptFromContentFilter:
              exemptSubForum || isStickyForumThread(thread),
        ),
      ),
    );
  }

  void _openTopEntry(
    BuildContext context,
    ForumDisplayPageState state,
    ForumDisplayTopEntry entry,
  ) {
    if (entry.tid.trim().isEmpty) {
      return;
    }
    openAdaptiveDetail(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ThreadDetailPage(
          tid: entry.tid,
          subject: entry.title,
          initialForumName: _forumNameForThreadDetail(state),
          exemptFromContentFilter: true,
        ),
      ),
    );
  }

  String? _forumNameForThreadDetail(ForumDisplayPageState state) {
    final title = state.title.trim();
    return title.isEmpty ? null : title;
  }

  void _openSubForum(BuildContext context, ForumDisplaySubForum subForum) {
    ref.read(exemptSubForumIdsProvider.notifier).record(subForum.fid);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ForumDisplayPage(
          fid: subForum.fid,
          title: subForum.title,
          isSubForum: true,
        ),
      ),
    );
  }

  Future<void> _openComposer(
    BuildContext context,
    ForumDisplayPageState state,
  ) async {
    final result = await openPostingComposer(
      context,
      target: PostingTarget(fid: state.fid),
    );
    if (!context.mounted || result?.sent != true) return;
    final feedback = readAccessFeedback(
      AppLocalizations.of(context),
      result!.readAccess,
    );
    if (feedback != null) {
      showTransientSnackBar(context, feedback);
    }
  }
}

class _ForumDisplayAppBarTitle extends StatefulWidget {
  const _ForumDisplayAppBarTitle({
    required this.projection,
    required this.statisticsReady,
    super.key,
  });

  final ForumDisplayContentProjection projection;
  final bool statisticsReady;

  @override
  State<_ForumDisplayAppBarTitle> createState() =>
      _ForumDisplayAppBarTitleState();
}

class _ForumDisplayAppBarTitleState extends State<_ForumDisplayAppBarTitle> {
  ({int todayPosts, int totalThreads, int rank})? _statistics;

  @override
  void initState() {
    super.initState();
    _updateStatistics();
  }

  @override
  void didUpdateWidget(covariant _ForumDisplayAppBarTitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateStatistics();
  }

  void _updateStatistics() {
    if (!widget.statisticsReady) return;
    final state = widget.projection.sourceState;
    // 同页刷新时保留统计行，仅首次就绪时做一次淡入。
    _statistics = (
      todayPosts: state.todayPosts,
      totalThreads: state.totalThreads,
      rank: state.rank,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textStyle = DefaultTextStyle.of(context).style;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ForumTextResolver.forumDisplayTitle(
            l10n,
            widget.projection.displayTitle,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 1),
        DefaultTextStyle.merge(
          style: textStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600),
          // 占位保持首帧单行副标题高度，避免加载完成后顶栏跳动。
          child: ExcludeSemantics(
            excluding: _statistics == null,
            child: AnimatedOpacity(
              key: const Key('forum-display-appbar-stats-fade'),
              opacity: _statistics == null ? 0 : 1,
              duration: AppMotion.reduceMotion(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              child: Row(
                key: const Key('forum-display-appbar-stats'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  _AppBarStatText(
                    label: l10n.forumDisplayToday,
                    value: _statistics?.todayPosts ?? 0,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: _AppBarStatText(
                      label: l10n.forumDisplayThreads,
                      value: _statistics?.totalThreads ?? 0,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _AppBarStatText(
                    label: l10n.forumDisplayRank,
                    value: _statistics?.rank ?? 0,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AppBarStatText extends StatelessWidget {
  const _AppBarStatText({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Text('$label $value', maxLines: 1, overflow: TextOverflow.ellipsis);
  }
}

Widget forumDisplayPreviewShell(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    home: Scaffold(body: SafeArea(child: child)),
  );
}

@Preview(
  name: 'Forum display thread card',
  group: 'Forum/Display',
  size: Size(393, 260),
  wrapper: forumDisplayPreviewShell,
)
Widget forumDisplayThreadCardPreview() {
  return ForumDisplayContent(
    projection: ForumDisplayContentProjection.raw(
      ForumDisplayPageState(
        fid: '33',
        title: '海域区',
        currentPage: 1,
        hasMore: false,
        isLoadingInitial: false,
        isLoadingMore: false,
        threads: [_forumDisplayPreviewThread],
        query: const ForumDisplayQuery(fid: '33'),
        todayPosts: 42,
        totalThreads: 120345,
        rank: 3,
        lastPage: 1,
      ),
      mode: TextConversionMode.none,
    ),
    scrollController: ScrollController(),
    filterAnchorKey: GlobalKey(),
    headImageKey: GlobalKey(),
    onLoadMore: () {},
    onLoadPrevious: () {},
    onSelectPage: (_) {},
    onOpenFilter: (_) {},
    onOpenThreadTag: (_) {},
    onOpenThread: (_) {},
    onOpenTopEntry: (_) {},
    onOpenSubForum: (_) {},
  );
}

final ForumThreadSummary _forumDisplayPreviewThread = ForumThreadSummary(
  tid: 'preview-thread',
  typeid: '86',
  sourceTagName: '讨论',
  subject: '后面楼主参加活动的应该就是梅小雪那篇武侠了吧',
  author: '蜥蜴少女与神明',
  replies: 128,
  views: 4096,
  dateline: '2026-06-23 12:48',
  uid: '278948',
  avatarUrl: 'https://bbs.yamibo.com/uc_server/data/avatar/000/27/89/48_avatar_small.jpg',
  authorUrl: 'https://bbs.yamibo.com/home.php?mod=space&uid=278948',
  threadUrl: 'https://bbs.yamibo.com/thread-preview-1-1.html',
  excerpt: '那篇很好啊我很喜欢，角色之间的互动很轻盈，读起来像是在夏天的海边慢慢展开的一封信。',
  sourceTagUrl:
      'https://bbs.yamibo.com/forum.php?mod=forumdisplay&fid=33&typeid=86',
  badgeLabel: '投票',
);
