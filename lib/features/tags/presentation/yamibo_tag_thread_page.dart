import 'dart:async';

import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/shared/widgets/feed_pagination_scroll_controller.dart';
import 'package:y300/shared/widgets/forum_pull_to_refresh.dart';
import 'package:y300/shared/widgets/native_pagination_bar.dart';
import 'package:y300/shared/widgets/network_content_reveal.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';
import 'package:flutter/material.dart';
import 'package:y300/app/navigation/main_shell_bottom_inset.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/shared/widgets/forum_thread_list_tile.dart';
import 'package:y300/app/navigation/adaptive_detail_host.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/features/blacklist/application/blacklist_sync_controller.dart';
import 'package:y300/features/blacklist/application/blacklist_display_preferences_controller.dart';
import 'package:y300/features/content_filter/application/blocked_keywords_controller.dart';
import 'package:y300/features/content_filter/application/blocked_threads_controller.dart';
import 'package:y300/features/content_filter/domain/services/keyword_filter_matcher.dart';
import 'package:y300/features/content_filter/domain/services/thread_block_identity.dart';
import 'package:y300/features/content_filter/presentation/widgets/keyword_filtered_thread_tile.dart';
import 'package:y300/features/content_filter/presentation/widgets/thread_block_menu_button.dart';
import 'package:y300/features/forum/presentation/widgets/forum_display_theme.dart';
import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';
import 'package:y300/features/tags/presentation/yamibo_tag_thread_page_controller.dart';
import 'package:y300/features/thread/presentation/thread_detail_page.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_status_views.dart';
import 'package:y300/shared/services/localized_error_summary.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/shared/widgets/forum_native_surface.dart';

class YamiboTagThreadPage extends ConsumerStatefulWidget {
  const YamiboTagThreadPage({
    super.key,
    required this.tagId,
    this.page = 1,
    this.title = '',
  });

  final String tagId;
  final int page;
  final String title;

  @override
  ConsumerState<YamiboTagThreadPage> createState() =>
      _YamiboTagThreadPageState();
}

class _YamiboTagThreadPageState extends ConsumerState<YamiboTagThreadPage> {
  final FeedPaginationScrollController _scrollController =
      FeedPaginationScrollController();
  final Set<String> _revealedKeywordThreadIds = <String>{};
  int? _lastObservedPage;
  int? _lastKeywordRevision;

  YamiboTagThreadPageArgs get _args => YamiboTagThreadPageArgs(
    tagId: widget.tagId,
    page: widget.page,
    title: widget.title,
  );

  @override
  void didUpdateWidget(covariant YamiboTagThreadPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tagId != widget.tagId || oldWidget.page != widget.page) {
      _scrollController.cancelReturn();
      _revealedKeywordThreadIds.clear();
      _lastObservedPage = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) {
      _scrollController.cancelReturn();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPage(YamiboTagThreadPageArgs args, int page) {
    final controller = ref.read(
      yamiboTagThreadPageControllerProvider(args).notifier,
    );
    bool isCurrent() =>
        mounted && _args == args && (ModalRoute.isCurrentOf(context) ?? true);
    return _scrollController.changePage(
      load: () => controller.loadPage(page),
      currentPage: () => ref
          .read(yamiboTagThreadPageControllerProvider(args))
          .value
          ?.data
          ?.pagination
          .currentPage,
      isCurrent: isCurrent,
      animate: () => !AppMotion.reduceMotion(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = _args;
    final asyncState = ref.watch(yamiboTagThreadPageControllerProvider(args));
    final controller = ref.read(
      yamiboTagThreadPageControllerProvider(args).notifier,
    );
    final l10n = AppLocalizations.of(context);
    ref.listen<AsyncValue<YamiboTagThreadPageState>>(
      yamiboTagThreadPageControllerProvider(args),
      (previous, next) {
        final nextState = next.value;
        if (nextState == null ||
            !nextState.isPageLoadError ||
            (nextState.failure == null &&
                nextState.errorMessage?.trim().isNotEmpty != true) ||
            nextState.pageErrorRevision == previous?.value?.pageErrorRevision) {
          return;
        }
        showTransientSnackBar(
          context,
          l10n.tagLoadFailed(
            LocalizedErrorSummary.resolve(
              l10n,
              nextState.failure ?? nextState.errorMessage,
            ),
          ),
          snackBarKey: const Key('yamibo-tag-page-load-failed'),
        );
      },
    );
    final state = asyncState.value ?? YamiboTagThreadPageState.initial(args);
    final palette = ForumDisplayThemePalette.resolve(Theme.of(context));
    final data = state.data;
    final hasInlineError =
        state.failure != null || state.errorMessage?.trim().isNotEmpty == true;
    final inlineErrorMessage = hasInlineError
        ? l10n.tagLoadFailed(
            LocalizedErrorSummary.resolve(
              l10n,
              state.failure ?? state.errorMessage,
            ),
          )
        : null;
    final blockedThreadIds = ref.watch(blockedThreadIdsProvider);
    final blacklistedUserIds = ref.watch(blacklistedUserIdsProvider);
    final hideBlacklistedThreads = ref.watch(hideBlacklistedThreadsProvider);
    final keywordRules = ref.watch(keywordFilterRulesProvider);
    final currentPage = data?.pagination.currentPage;
    if ((currentPage != null && currentPage != _lastObservedPage) ||
        (_lastKeywordRevision != null &&
            _lastKeywordRevision != keywordRules.revision)) {
      _revealedKeywordThreadIds.clear();
    }
    _lastObservedPage = currentPage;
    _lastKeywordRevision = keywordRules.revision;

    final visibleEntries =
        <({ForumTagTopicSummary thread, bool isKeywordFiltered, String tid})>[];
    for (final thread in data?.topics ?? const <ForumTagTopicSummary>[]) {
      final normalizedTid =
          ThreadBlockIdentity.normalizeTid(thread.tid) ?? thread.tid.trim();
      if (blockedThreadIds.contains(normalizedTid)) {
        continue;
      }
      if (hideBlacklistedThreads &&
          thread.authorId != null &&
          blacklistedUserIds.contains(thread.authorId!.trim())) {
        continue;
      }
      final matchedKeyword = KeywordFilterMatcher.matchThreadListItem(
        subject: thread.title,
        ruleSet: keywordRules,
        authorId: thread.authorId,
      );
      if (matchedKeyword != null && keywordRules.hideBlockedContentCompletely) {
        continue;
      }
      visibleEntries.add((
        thread: thread,
        isKeywordFiltered: matchedKeyword != null,
        tid: normalizedTid,
      ));
    }
    final hiddenByRules =
        data != null && data.topics.isNotEmpty && visibleEntries.isEmpty;
    final appBarTitle = data?.tag.name?.trim().isNotEmpty == true
        ? data!.tag.name!
        : (state.title.trim().isNotEmpty ? state.title : l10n.tagTitleFallback);

    return Scaffold(
      key: const Key('yamibo-tag-thread-page'),
      backgroundColor: palette.background,
      appBar: AppPageAppBar(
        scrollToTop: true,
        leading: adaptiveDetailBackButton(context),
        title: appBarTitle,
      ),
      body: NetworkContentReveal(
        identity: widget.tagId,
        isLoading: asyncState.isLoading && data == null,
        hasContent: data != null,
        child: asyncState.isLoading && data == null
            ? AppLoadingState(label: l10n.commonLoading)
            : data == null
            ? _TagPageErrorView(
                message: l10n.tagLoadFailed(
                  LocalizedErrorSummary.resolve(
                    l10n,
                    state.failure ?? state.errorMessage,
                  ),
                ),
                onRetry: controller.refresh,
              )
            : ForumPullToRefresh(
                onRefresh: controller.refresh,
                child: EInkScrollPager(
                  controller: _scrollController,
                  cornerPadding: EdgeInsets.only(
                    right: 12,
                    bottom: 16 + mainShellBottomScrollInset(context),
                  ),
                  edgeBottomInset: mainShellBottomScrollInset(context),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _scrollController.handleScrollNotification,
                    child: ListView(
                      key: const Key('yamibo-tag-thread-list'),
                      controller: _scrollController,
                      physics: ForumPullToRefresh.scrollPhysics,
                      padding: EdgeInsets.fromLTRB(
                        10,
                        8,
                        10,
                        18 + mainShellBottomScrollInset(context),
                      ),
                      children: [
                        _TagHeaderCard(data: data, palette: palette),
                        const SizedBox(height: 8),
                        if (inlineErrorMessage != null &&
                            !state.isPageLoadError)
                          _InlineError(
                            key: const Key('yamibo-tag-refresh-inline-error'),
                            message: inlineErrorMessage,
                            palette: palette,
                          ),
                        if (data.topics.isEmpty)
                          const _EmptyTagThreadList()
                        else if (hiddenByRules)
                          _BlockedTagThreadList(
                            palette: palette,
                            hasMore:
                                data.pagination.hasNext == true ||
                                (data.pagination.totalPages != null &&
                                    data.pagination.currentPage <
                                        data.pagination.totalPages!),
                          )
                        else
                          for (final entry in visibleEntries) ...[
                            Builder(
                              builder: (context) {
                                final thread = entry.thread;
                                final revealed =
                                    entry.isKeywordFiltered &&
                                    _revealedKeywordThreadIds.contains(
                                      entry.tid,
                                    );
                                if (entry.isKeywordFiltered && !revealed) {
                                  return KeywordFilteredThreadPlaceholder(
                                    tid: thread.tid,
                                    palette: palette,
                                    onRevealOnce: () {
                                      setState(
                                        () => _revealedKeywordThreadIds.add(
                                          entry.tid,
                                        ),
                                      );
                                    },
                                  );
                                }
                                final card = _TagThreadCard(
                                  thread: thread,
                                  capabilities: state.capabilities,
                                  palette: palette,
                                  onTap: () => _openThread(
                                    context,
                                    thread,
                                    bypassKeywordThreadGate: revealed,
                                  ),
                                );
                                if (!revealed) {
                                  return card;
                                }
                                return KeywordRevealedThreadWrapper(
                                  tid: thread.tid,
                                  authorId: thread.authorId,
                                  authorName: thread.authorName,
                                  palette: palette,
                                  onHideAgain: () {
                                    setState(
                                      () => _revealedKeywordThreadIds.remove(
                                        entry.tid,
                                      ),
                                    );
                                  },
                                  child: card,
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                          ],
                        _TagPager(
                          data: data,
                          capabilities: state.capabilities,
                          isLoading: state.isLoadingPage,
                          onSelectPage: (page) {
                            unawaited(_loadPage(args, page));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  void _openThread(
    BuildContext context,
    ForumTagTopicSummary thread, {
    bool bypassKeywordThreadGate = false,
  }) {
    openAdaptiveDetail(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ThreadDetailPage(
          tid: thread.tid,
          subject: thread.title,
          bypassKeywordThreadGate: bypassKeywordThreadGate,
        ),
      ),
    );
  }
}

class _TagHeaderCard extends StatelessWidget {
  const _TagHeaderCard({required this.data, required this.palette});

  final ForumTagDirectoryData data;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final total = data.pagination.totalPages;
    final page = data.pagination.currentPage;
    final pageLabel = total == null
        ? AppLocalizations.of(context).commonPage(page)
        : AppLocalizations.of(context).commonPageOf(page, total);
    return DecoratedBox(
      key: const Key('yamibo-tag-header-card'),
      decoration: _tagSurfaceDecoration(
        palette,
        eInk: EInkModeScope.of(context),
      ),
      child: Material(
        color: palette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.sell_outlined, size: 17, color: palette.accent),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  data.tag.name ??
                      AppLocalizations.of(context).tagTitleFallback,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: palette.title,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.42,
                ),
                child: Text(
                  pageLabel,
                  key: const Key('yamibo-tag-header-page-label'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.bodyText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagThreadCard extends StatelessWidget {
  const _TagThreadCard({
    required this.thread,
    required this.capabilities,
    required this.palette,
    required this.onTap,
  });

  final ForumTagTopicSummary thread;
  final ForumTagDirectoryReadCapabilities? capabilities;
  final ForumDisplayThemePalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lastPostLine = <String>[
      if (capabilities?.supports(ForumTagDirectoryCapability.topicLastPost) ==
              true &&
          thread.lastPosterName?.trim().isNotEmpty == true)
        thread.lastPosterName!,
      if (capabilities?.supports(ForumTagDirectoryCapability.topicLastPost) ==
              true &&
          thread.lastPostAt?.trim().isNotEmpty == true)
        thread.lastPostAt!,
    ].join(' · ');
    return ForumThreadListTile(
      key: Key('yamibo-tag-thread-${thread.tid}'),
      title: thread.title,
      titleKey: Key('yamibo-tag-thread-title-${thread.tid}'),
      titleColor: palette.threadTitle,
      surfaceColor: palette.surfaceContainerLow,
      shadowColor: palette.stateLayer,
      onTap: onTap,
      trailing: ThreadBlockMenuButton(
        tid: thread.tid,
        subject: thread.title,
        authorId: thread.authorId,
        author: thread.authorName,
        color: palette.bodyText,
      ),
      metadata: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_hasAuthorMetadata(thread))
            _TagAuthorMetadata(
              thread: thread,
              capabilities: capabilities,
              palette: palette,
            ),
          if (lastPostLine.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                AppLocalizations.of(context).tagLastPost(lastPostLine),
                key: Key('yamibo-tag-thread-last-post-${thread.tid}'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: _hasFooterMetadata(thread)
                ? _TagThreadFooter(
                    thread: thread,
                    capabilities: capabilities,
                    palette: palette,
                  )
                : const SizedBox.shrink(),
          ),
          if (capabilities?.supports(
                    ForumTagDirectoryCapability.topicAttachmentFlags,
                  ) ==
                  true &&
              thread.hasImageAttachment == true)
            Icon(
              Icons.image_outlined,
              key: Key('yamibo-tag-thread-attachment-${thread.tid}'),
              size: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }

  bool _hasAuthorMetadata(ForumTagTopicSummary thread) {
    final canAuthor =
        capabilities?.supports(ForumTagDirectoryCapability.topicAuthor) == true;
    final canCreatedAt =
        capabilities?.supports(ForumTagDirectoryCapability.topicCreationTime) ==
        true;
    return (canAuthor && thread.authorName?.trim().isNotEmpty == true) ||
        (canCreatedAt && thread.createdAt?.trim().isNotEmpty == true);
  }

  bool _hasFooterMetadata(ForumTagTopicSummary thread) {
    final canForum =
        capabilities?.supports(ForumTagDirectoryCapability.topicForum) == true;
    final canReplies =
        capabilities?.supports(ForumTagDirectoryCapability.topicReplyCount) ==
        true;
    final canViews =
        capabilities?.supports(ForumTagDirectoryCapability.topicViewCount) ==
        true;
    return (canReplies && thread.replyCount != null) ||
        (canViews && thread.viewCount != null) ||
        (canForum && thread.forumName?.trim().isNotEmpty == true);
  }
}

class _TagAuthorMetadata extends StatelessWidget {
  const _TagAuthorMetadata({
    required this.thread,
    required this.capabilities,
    required this.palette,
  });

  final ForumTagTopicSummary thread;
  final ForumTagDirectoryReadCapabilities? capabilities;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final author =
        capabilities?.supports(ForumTagDirectoryCapability.topicAuthor) == true
        ? thread.authorName?.trim()
        : null;
    final createdAt =
        capabilities?.supports(ForumTagDirectoryCapability.topicCreationTime) ==
            true
        ? thread.createdAt?.trim()
        : null;
    final baseStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: palette.bodyText,
      fontWeight: FontWeight.w500,
      height: 1.2,
    );
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          if (author?.isNotEmpty == true)
            TextSpan(
              text: author,
              style: baseStyle?.copyWith(
                color: palette.author,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (author?.isNotEmpty == true && createdAt?.isNotEmpty == true)
            const TextSpan(text: ' · '),
          if (createdAt?.isNotEmpty == true) TextSpan(text: createdAt),
        ],
      ),
      key: Key('yamibo-tag-thread-author-${thread.tid}'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _TagThreadFooter extends StatelessWidget {
  const _TagThreadFooter({
    required this.thread,
    required this.capabilities,
    required this.palette,
  });

  final ForumTagTopicSummary thread;
  final ForumTagDirectoryReadCapabilities? capabilities;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final forumName =
        capabilities?.supports(ForumTagDirectoryCapability.topicForum) == true
        ? thread.forumName?.trim()
        : null;
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (capabilities?.supports(
                  ForumTagDirectoryCapability.topicReplyCount,
                ) ==
                true &&
            thread.replyCount != null)
          _TagMetric(
            key: Key('yamibo-tag-thread-replies-${thread.tid}'),
            icon: Icons.chat_bubble_outline,
            value: thread.replyCount!,
            semanticsLabel: l10n.tagReplies(thread.replyCount!),
            palette: palette,
          ),
        if (capabilities?.supports(
                  ForumTagDirectoryCapability.topicViewCount,
                ) ==
                true &&
            thread.viewCount != null)
          _TagMetric(
            key: Key('yamibo-tag-thread-views-${thread.tid}'),
            icon: Icons.visibility_outlined,
            value: thread.viewCount!,
            semanticsLabel: l10n.tagViews(thread.viewCount!),
            palette: palette,
          ),
        if (forumName?.isNotEmpty == true)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 154),
            child: _TagForumChip(
              key: Key('yamibo-tag-thread-forum-${thread.tid}'),
              label: forumName!,
              palette: palette,
            ),
          ),
      ],
    );
  }
}

class _TagMetric extends StatelessWidget {
  const _TagMetric({
    super.key,
    required this.icon,
    required this.value,
    required this.semanticsLabel,
    required this.palette,
  });

  final IconData icon;
  final int value;
  final String semanticsLabel;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final eInk = EInkModeScope.of(context);
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: eInk
                ? palette.surfaceContainerLow
                : palette.surfaceContainerHigh.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(8),
            border: eInk ? Border.all(color: palette.outlineSoft) : null,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 13, color: palette.bodyText),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      value.toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.bodyText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TagForumChip extends StatelessWidget {
  const _TagForumChip({super.key, required this.label, required this.palette});

  final String label;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final eInk = EInkModeScope.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: eInk
            ? palette.surfaceContainerLow
            : palette.surfaceContainerHigh.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(8),
        border: eInk ? Border.all(color: palette.outlineSoft) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: palette.tag, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _TagPager extends StatelessWidget {
  const _TagPager({
    required this.data,
    required this.capabilities,
    required this.isLoading,
    required this.onSelectPage,
  });

  final ForumTagDirectoryData data;
  final ForumTagDirectoryReadCapabilities? capabilities;
  final bool isLoading;
  final ValueChanged<int> onSelectPage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentPage = data.pagination.currentPage;
    final supportsDirection =
        capabilities?.supports(
          ForumTagDirectoryCapability.directionalPagination,
        ) ==
        true;
    final supportsTotalPages =
        capabilities?.supports(ForumTagDirectoryCapability.totalPageCount) ==
        true;
    final lastPage = supportsDirection && supportsTotalPages
        ? data.pagination.totalPages
        : null;
    final canLoadPrevious =
        supportsDirection && data.pagination.hasPrevious == true;
    final hasMore = supportsDirection && data.pagination.hasNext == true;
    return NativePaginationBar(
      key: const Key('yamibo-tag-pager'),
      padding: const EdgeInsets.only(top: 2),
      currentPage: currentPage,
      lastPage: lastPage,
      hasMore: hasMore,
      canLoadPrevious: canLoadPrevious,
      isLoading: isLoading,
      onLoadPrevious: () => onSelectPage(currentPage - 1),
      onLoadNext: () => onSelectPage(currentPage + 1),
      onSelectPage: onSelectPage,
      previousLabel: l10n.commonPreviousPage,
      currentLabel: l10n.commonPage(currentPage),
      nextLabel: hasMore ? l10n.commonNextPage : l10n.commonNoMore,
      previousButtonKey: const Key('yamibo-tag-previous-page-button'),
      currentPageButtonKey: const Key('yamibo-tag-current-page-button'),
      nextButtonKey: const Key('yamibo-tag-next-page-button'),
      menuKeyPrefix: 'yamibo-tag',
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({super.key, required this.message, required this.palette});

  final String message;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          palette.warning.withValues(alpha: 0.08),
          palette.surfaceContainerLow,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: palette.warning, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _EmptyTagThreadList extends StatelessWidget {
  const _EmptyTagThreadList();

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      key: const Key('yamibo-tag-empty'),
      title: AppLocalizations.of(context).tagEmpty,
    );
  }
}

class _BlockedTagThreadList extends StatelessWidget {
  const _BlockedTagThreadList({required this.palette, required this.hasMore});

  final ForumDisplayThemePalette palette;
  final bool hasMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      key: const Key('yamibo-tag-blocked'),
      decoration: _tagSurfaceDecoration(
        palette,
        eInk: EInkModeScope.of(context),
      ),
      child: Material(
        color: palette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Text(
                l10n.contentFilterHiddenOnPage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: palette.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (hasMore) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.contentFilterHiddenOnPageHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: palette.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TagPageErrorView extends StatelessWidget {
  const _TagPageErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppErrorState(
      message: message,
      retryLabel: AppLocalizations.of(context).commonRetry,
      retryKey: const Key('yamibo-tag-retry-button'),
      onRetry: onRetry,
    );
  }
}

BoxDecoration _tagSurfaceDecoration(
  ForumDisplayThemePalette palette, {
  bool eInk = false,
}) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    boxShadow: ForumNativeSurfaceShadows.card(palette.stateLayer, eInk: eInk),
  );
}
