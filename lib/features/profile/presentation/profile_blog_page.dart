import 'dart:async';

import 'package:y300/app/navigation/adaptive_detail_host.dart';
import 'package:y300/shared/widgets/app_loading_indicator.dart';
import 'package:y300/app/content_rendering/native_forum_html_render_theme_factory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/app/theme/app_theme_semantics.dart';
import 'package:y300/core/clipboard/clipboard_providers.dart';
import 'package:y300/core/clipboard/clipboard_text_writer.dart';
import 'package:y300/core/network/yamibo_forum_transport_providers.dart';
import 'package:y300/features/cache/domain/models/forum_image_load_spec.dart';
import 'package:y300/features/cache/domain/models/image_cache_models.dart';
import 'package:y300/features/auth/presentation/login_page.dart';
import 'package:y300/features/profile/presentation/blog/blog_comment_page.dart';
import 'package:y300/features/profile/presentation/blog/blog_content_actions.dart';
import 'package:y300/features/profile/presentation/blog/blog_detail_failure_feedback.dart';
import 'package:y300/features/profile/presentation/blog/blog_detail_header.dart';
import 'package:y300/features/profile/presentation/blog/blog_detail_metadata.dart';
import 'package:y300/features/profile/presentation/blog/blog_history_visit_observer.dart';
import 'package:y300/features/profile/presentation/blog/blog_surface.dart';
import 'package:y300/features/profile/presentation/blog/blog_scope_pager.dart';
import 'package:y300/features/profile/presentation/blog/blog_text_tabs.dart';
import 'package:y300/features/profile/presentation/blog/blog_image_reader_page.dart';
import 'package:y300/features/profile/presentation/blog/blog_action_page.dart';
import 'package:y300/features/profile/presentation/blog/blog_editor_routes.dart';
import 'package:y300/features/profile/presentation/blog/blog_web_navigation.dart';
import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';
import 'package:y300/features/profile/presentation/blog/blog_feed_controller.dart';
import 'package:y300/features/profile/presentation/blog/blog_detail_controller.dart';
import 'package:y300/features/profile/presentation/blog/blog_read_providers.dart';
import 'package:y300/features/profile/presentation/blog/blog_read_view.dart';
import 'package:y300/features/profile/presentation/blog/blog_content_link_navigation.dart';
import 'package:y300/features/profile/presentation/blog/blog_content_projection.dart';
import 'package:y300/features/profile/presentation/blog/blog_content_projection_provider.dart';
import 'package:y300/features/profile/data/providers/profile_read_providers.dart';

import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/features/profile/presentation/profile_text_resolver.dart';
import 'package:y300/features/profile/presentation/profile_user_link.dart';
import 'package:y300/features/content_rendering_shared/content_rendering.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/adaptive_panel.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
import 'package:y300/shared/widgets/app_status_views.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/shared/widgets/delayed_loading_status.dart';
import 'package:y300/shared/widgets/feed_pagination_scroll_controller.dart';
import 'package:y300/shared/widgets/forum_cached_avatar.dart';
import 'package:y300/shared/widgets/forum_content_spacing.dart';
import 'package:y300/shared/widgets/forum_inline_selection_scope.dart';
import 'package:y300/shared/widgets/forum_pull_to_refresh.dart';
import 'package:y300/shared/widgets/native_pagination_bar.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';

export 'package:y300/features/profile/presentation/blog/blog_feed_controller.dart';
export 'package:y300/features/profile/presentation/blog/blog_detail_controller.dart';
export 'package:y300/features/profile/presentation/blog/blog_read_providers.dart';

part 'blog/profile_blog_detail_page.dart';

class ProfileBlogPage extends ConsumerStatefulWidget {
  const ProfileBlogPage({
    super.key,
    this.initialScope = UserBlogFeedScope.public,
    this.initialOrder = UserBlogOrder.latest,
    this.ownerUserId,
    this.isActive = true,
    this.initialPage = 1,
    this.initialCategoryId,
    this.initialPersonalCategoryId,
  });

  final UserBlogFeedScope initialScope;
  final UserBlogOrder initialOrder;
  final String? ownerUserId;
  final bool isActive;
  final int initialPage;
  final String? initialCategoryId;
  final String? initialPersonalCategoryId;

  factory ProfileBlogPage.fromQuery(UserBlogDirectoryQuery query) =>
      ProfileBlogPage(
        initialScope: query.scope,
        initialOrder: query.order ?? UserBlogOrder.latest,
        ownerUserId: query.ownerUserId,
        initialPage: query.page,
        initialCategoryId: query.categoryId,
        initialPersonalCategoryId: query.personalCategoryId,
      );

  @override
  ConsumerState<ProfileBlogPage> createState() => _ProfileBlogPageState();
}

class _ProfileBlogPageState extends ConsumerState<ProfileBlogPage> {
  @override
  Widget build(BuildContext context) {
    final args = ProfileBlogPageArgs(
      initialScope: widget.initialScope,
      initialOrder: widget.initialOrder,
      ownerUserId: widget.ownerUserId,
      routeOwner: this,
      initialPage: widget.initialPage,
      initialCategoryId: widget.initialCategoryId,
      initialPersonalCategoryId: widget.initialPersonalCategoryId,
    );
    final controller = ref.watch(profileBlogListProvider(args));
    final palette = Theme.of(context).y300NativeContent;
    final l10n = AppLocalizations.of(context);
    final referer = ref.watch(forumImageRefererProvider);
    return BlogReadView<UserBlogDirectoryPageState>(
      key: ObjectKey(controller),
      listenable: controller,
      setActive: controller.setActive,
      isActive: widget.isActive,
      builder: (context, state, _) => Scaffold(
        backgroundColor: palette.background,
        appBar: AppPageAppBar(
          scrollToTop: true,
          leading: adaptiveDetailBackButton(context),
          title: l10n.profileBlogTitle,
          actions: [
            IconButton(
              key: const Key('blog-write'),
              tooltip: l10n.profileBlogWrite,
              onPressed: () async {
                final result = await openBlogEditorPage(context, ref);
                if (!mounted ||
                    result == null ||
                    !context.mounted ||
                    ref.read(blogAccountIdProvider) !=
                        result.receipt.target.actorUserId) {
                  return;
                }
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => ProfileBlogDetailPage(
                      ownerUserId: result.receipt.target.ownerUserId,
                      blogId: result.receipt.blogId,
                      initialTitle: result.subject,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit_note),
            ),
          ],
        ),
        body: widget.ownerUserId == null
            ? BlogScopePager(
                key: ObjectKey(controller),
                selectedScope: state.query.scope,
                onSelected: controller.selectScope,
                pageBuilder: (context, scope) => _ProfileBlogFeedPage(
                  controller: controller,
                  state: controller.stateForScope(scope),
                  imageReferer: referer,
                  isActive: widget.isActive && state.query.scope == scope,
                ),
              )
            : _ProfileBlogFeedPage(
                controller: controller,
                state: state,
                imageReferer: referer,
                isActive: widget.isActive,
              ),
      ),
    );
  }
}

class _ProfileBlogFeedPage extends ConsumerWidget {
  const _ProfileBlogFeedPage({
    required this.controller,
    required this.state,
    required this.imageReferer,
    required this.isActive,
  });

  final ProfileBlogPageController controller;
  final UserBlogDirectoryPageState state;
  final String imageReferer;
  final bool isActive;

  // An outgoing page can still receive gestures during the swipe animation.
  // Bind its actions to the query it displays, not the newly selected feed.
  bool get _isCurrent => isActive && controller.value.query == state.query;

  void _whenCurrent(VoidCallback action) {
    if (_isCurrent) action();
  }

  Future<void> _refresh() => _isCurrent ? controller.refresh() : Future.value();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Theme.of(context).y300NativeContent;
    final l10n = AppLocalizations.of(context);
    final unauthorized = switch (state.failure) {
      DataReadFailure(kind: DataReadFailureKind.unauthorized) => true,
      _ => false,
    };
    return Column(
      children: [
        if (state.query.scope == UserBlogFeedScope.public)
          _OrderTabs(
            activeOrder: state.query.order ?? UserBlogOrder.latest,
            onSelect: (order) =>
                _whenCurrent(() => controller.selectOrder(order)),
          ),
        if (state.categories.isNotEmpty)
          _CategoryFilter(
            query: state.query,
            categories: state.categories,
            onSelect: (category) =>
                _whenCurrent(() => controller.selectCategory(category)),
          ),
        Expanded(
          child: state.data != null
              ? AppRefreshIndicator(
                  onRefresh: _refresh,
                  child: _ProfileBlogListContent(
                    key: ValueKey((
                      controller.accountId,
                      state.query.scope,
                      state.query.order,
                      state.query.ownerUserId,
                      state.query.categoryId,
                      state.query.personalCategoryId,
                    )),
                    controller: controller,
                    state: state,
                    isActive: isActive,
                    accountId: controller.accountId,
                    palette: palette,
                    imageReferer: imageReferer,
                    onOpenBlog: (item) => _whenCurrent(
                      () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProfileBlogDetailPage(
                            ownerUserId: item.ownerUserId,
                            blogId: item.blogId,
                            initialTitle: item.title,
                          ),
                        ),
                      ),
                    ),
                    onAction: (item, action) => _whenCurrent(
                      () => action == UserBlogAction.edit
                          ? openBlogEditorPage(
                              context,
                              ref,
                              ownerUserId: item.ownerUserId,
                              blogId: item.blogId,
                            )
                          : openBlogActionPage(
                              context,
                              ref,
                              ownerUserId: item.ownerUserId,
                              blogId: item.blogId,
                              action: action,
                            ),
                    ),
                  ),
                )
              : !isActive
              ? const SizedBox.expand()
              : state.failure == null
              ? _BlogLoadingBody(label: l10n.profileBlogLoadingList)
              : AppErrorState(
                  message: ProfileTextResolver.blogReadError(
                    l10n,
                    state.failure,
                  ),
                  retryLabel: unauthorized
                      ? l10n.authLoginTitle
                      : l10n.commonRetry,
                  onRetry: unauthorized
                      ? () => _whenCurrent(
                          () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                          ),
                        )
                      : _refresh,
                  secondaryAction: TextButton(
                    key: const Key('blog-read-open-web'),
                    onPressed: () => _whenCurrent(
                      () => openBlogWebPage(
                        context,
                        ref,
                        expectedActor: ref.read(blogAccountIdProvider),
                        destination: (navigation) =>
                            navigation.directory(state.query),
                      ),
                    ),
                    child: Text(l10n.profileBlogOpenWeb),
                  ),
                ),
        ),
      ],
    );
  }
}

class _ProfileBlogListContent extends StatefulWidget {
  const _ProfileBlogListContent({
    super.key,
    required this.controller,
    required this.state,
    required this.isActive,
    required this.accountId,
    required this.palette,
    required this.imageReferer,
    required this.onOpenBlog,
    required this.onAction,
  });

  final ProfileBlogPageController controller;
  final UserBlogDirectoryPageState state;
  final bool isActive;
  final String? accountId;
  final Y300NativeContentColors palette;
  final String imageReferer;
  final ValueChanged<UserBlogSummary> onOpenBlog;
  final void Function(UserBlogSummary item, UserBlogAction action) onAction;

  @override
  State<_ProfileBlogListContent> createState() =>
      _ProfileBlogListContentState();
}

class _ProfileBlogListContentState extends State<_ProfileBlogListContent> {
  final _scrollController = FeedPaginationScrollController();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleFeedChanged);
  }

  void _handleFeedChanged() {
    // TabBarView can retain the outgoing widget during its transition.
    // The source notification retires work before that widget updates.
    final controller = widget.controller;
    final state = controller.value;
    if (_feedIdentity(state.query) != _feedIdentity(widget.state.query)) {
      _scrollController.cancelReturn();
      return;
    }
    if (state.data == null ||
        state.failure == null ||
        state.requestedPage != null ||
        !widget.isActive) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !widget.isActive ||
          !identical(widget.controller, controller) ||
          !identical(controller.value, state) ||
          ModalRoute.isCurrentOf(context) == false) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      showTransientSnackBar(
        context,
        ProfileTextResolver.blogReadError(l10n, state.failure),
        snackBarKey: const Key('profile-blog-refresh-failed'),
      );
    });
  }

  @override
  void didUpdateWidget(covariant _ProfileBlogListContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller.removeListener(_handleFeedChanged);
      widget.controller.addListener(_handleFeedChanged);
    }
    if (!widget.isActive ||
        !identical(oldWidget.controller, widget.controller)) {
      _scrollController.cancelReturn();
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
    widget.controller.removeListener(_handleFeedChanged);
    _scrollController.dispose();
    super.dispose();
  }

  Object _feedIdentity(UserBlogDirectoryQuery query) => (
    query.scope,
    query.order,
    query.ownerUserId,
    query.categoryId,
    query.personalCategoryId,
  );

  Future<void> _loadPage(int page) {
    final controller = widget.controller;
    final feed = _feedIdentity(widget.state.query);
    bool isCurrent() =>
        mounted &&
        identical(widget.controller, controller) &&
        widget.isActive &&
        _feedIdentity(controller.value.query) == feed &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (!isCurrent() || widget.state.isLoading) return Future.value();
    return _scrollController.changePage(
      load: () => controller.loadPageNumber(page),
      currentPage: () => controller.value.data?.pagination.currentPage,
      isCurrent: isCurrent,
      animate: () => !AppMotion.reduceMotion(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final palette = widget.palette;
    final data = state.data!;
    final l10n = AppLocalizations.of(context);
    final failedPage = state.failure != null ? state.requestedPage : null;
    return KeyedSubtree(
      key: const Key('profile-blog-list'),
      child: EInkScrollPager(
        controller: _scrollController,
        child: NotificationListener<ScrollNotification>(
          onNotification: _scrollController.handleScrollNotification,
          child: ListView.builder(
            key: PageStorageKey((
              widget.accountId,
              state.query.scope,
              state.query.order,
              state.query.ownerUserId,
              state.query.categoryId,
              state.query.personalCategoryId,
            )),
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            itemCount: data.items.length + 1,
            itemBuilder: (context, index) {
              if (index == data.items.length) {
                return Column(
                  children: [
                    if (data.items.isEmpty)
                      AppEmptyState(title: l10n.profileBlogEmpty),
                    _PaginationBar(
                      state: state,
                      onLoadPreviousPage: () =>
                          unawaited(_loadPage(state.currentPage - 1)),
                      onLoadNextPage: () =>
                          unawaited(_loadPage(state.currentPage + 1)),
                      onRetryPage: failedPage == null
                          ? null
                          : () => unawaited(_loadPage(failedPage)),
                      onSelectPage: (page) async {
                        // The picker route must close before checking ownership.
                        await WidgetsBinding.instance.endOfFrame;
                        if (mounted) await _loadPage(page);
                      },
                    ),
                  ],
                );
              }
              final item = data.items[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ProfileBlogListCard(
                  key: Key('profile-blog-item-${item.blogId}'),
                  item: item,
                  capabilities: state.capabilities,
                  palette: palette,
                  imageReferer: widget.imageReferer,
                  onTap: () => widget.onOpenBlog(item),
                  onAction: (action) => widget.onAction(item, action),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CategoryFilter extends ConsumerWidget {
  const _CategoryFilter({
    required this.query,
    required this.categories,
    required this.onSelect,
  });
  final UserBlogDirectoryQuery query;
  final List<UserBlogCategory> categories;
  final ValueChanged<String?> onSelect;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final display = watchBlogDisplayText(
      ref,
      BlogContentSource(
        text: [for (final category in categories) category.name],
      ),
    );
    final selected = query.categoryId ?? query.personalCategoryId;
    return BlogTextTabs<String?>(
      key: const Key('profile-blog-category-tabs'),
      selectedValue: selected == '0' ? null : selected,
      onSelected: onSelect,
      tabs: [
        BlogTextTab(
          key: const Key('profile-blog-category-all'),
          value: null,
          label: AppLocalizations.of(context).profileBlogAllCategories,
        ),
        for (final category in categories)
          if (category.id != '0')
            BlogTextTab(
              key: Key('profile-blog-category-${category.id}'),
              value: category.id,
              label: display.text(category.name),
            ),
      ],
    );
  }
}

class _OrderTabs extends StatelessWidget {
  const _OrderTabs({required this.activeOrder, required this.onSelect});

  final UserBlogOrder activeOrder;
  final ValueChanged<UserBlogOrder> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlogTextTabs<UserBlogOrder>(
      key: const Key('profile-blog-order-tabs'),
      selectedValue: activeOrder,
      onSelected: onSelect,
      tabs: [
        for (final order in UserBlogOrder.values)
          BlogTextTab(
            key: Key('profile-blog-order-${order.name}'),
            value: order,
            label: ProfileTextResolver.blogOrderShort(l10n, order),
            description: ProfileTextResolver.blogOrder(l10n, order),
          ),
      ],
    );
  }
}

class _ProfileBlogListCard extends ConsumerWidget {
  const _ProfileBlogListCard({
    super.key,
    required this.item,
    required this.capabilities,
    required this.palette,
    required this.imageReferer,
    required this.onTap,
    required this.onAction,
  });

  final UserBlogSummary item;
  final UserBlogDirectoryReadCapabilities? capabilities;
  final Y300NativeContentColors palette;
  final String imageReferer;
  final VoidCallback onTap;
  final ValueChanged<UserBlogAction> onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final display = watchBlogDisplayText(ref, BlogContentSource.summary(item));
    final textTheme = Theme.of(context).textTheme;
    final showAuthor =
        capabilities?.supports(UserBlogDirectoryCapability.author) == true &&
        item.authorName?.isNotEmpty == true;
    final showPublishedAt =
        capabilities?.supports(UserBlogDirectoryCapability.publishedAtText) ==
            true &&
        item.publishedAtText?.trim().isNotEmpty == true;
    return BlogSurface(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (capabilities?.supports(
                    UserBlogDirectoryCapability.avatarReference,
                  ) ==
                  true)
                _ProfileBlogAvatar(
                  imageUrl: item.avatarUrl,
                  ownerId: item.ownerUserId,
                  userId: item.ownerUserId,
                  radius: 18,
                  imageReferer: imageReferer,
                  compact: true,
                ),
              if (capabilities?.supports(
                    UserBlogDirectoryCapability.avatarReference,
                  ) ==
                  true)
                const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showAuthor)
                      ProfileUserLink(
                        key: Key('blog-list-author-${item.blogId}'),
                        userId: item.ownerUserId,
                        compact: true,
                        child: Text(
                          item.authorName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: palette.author,
                            fontWeight: FontWeight.w700,
                            height: 1.08,
                          ),
                        ),
                      ),
                    if (showPublishedAt) ...[
                      if (showAuthor) const SizedBox(height: 3),
                      Text(
                        display.text(item.publishedAtText!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: palette.muted,
                          fontWeight: FontWeight.w600,
                          height: 1.08,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              BlogActionMenu(
                key: Key('blog-list-actions-${item.blogId}'),
                actions: item.actions,
                onSelected: onAction,
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            display.text(item.title),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              color: palette.itemTitle,
              fontWeight: FontWeight.w700,
              height: 1.28,
            ),
          ),
          if (item.categoryNames.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.categoryNames.map(display.text).join(' · '),
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: palette.muted),
            ),
          ],
          if (capabilities?.supports(UserBlogDirectoryCapability.excerpt) ==
                  true &&
              item.excerpt != null) ...[
            const SizedBox(height: 6),
            Text(
              display.text(item.excerpt!),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(
                color: palette.body,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.state,
    required this.onLoadPreviousPage,
    required this.onLoadNextPage,
    required this.onRetryPage,
    required this.onSelectPage,
  });

  final UserBlogDirectoryPageState state;
  final VoidCallback onLoadPreviousPage;
  final VoidCallback onLoadNextPage;
  final VoidCallback? onRetryPage;
  final ValueChanged<int> onSelectPage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failedPage = state.failure != null ? state.requestedPage : null;
    final nextLabel = state.hasMore ? l10n.commonNextPage : l10n.commonNoMore;
    final paginationBar = NativePaginationBar(
      key: const Key('profile-blog-pagination'),
      previousButtonKey: const Key('profile-blog-previous-page-button'),
      currentPageButtonKey: const Key('profile-blog-current-page-button'),
      nextButtonKey: const Key('profile-blog-next-page-button'),
      menuKeyPrefix: 'profile-blog',
      currentPage: state.currentPage,
      lastPage: state.lastPage,
      hasMore: state.hasMore,
      canLoadPrevious: state.canLoadPrevious,
      isLoading: state.isLoading,
      loadingNextChild: state.requestedPage == null
          ? Text(nextLabel)
          : DelayedLoadingStatus(
              label: l10n.profileBlogLoadingPage,
              beforeDelay: Text(nextLabel),
            ),
      onLoadPrevious: onLoadPreviousPage,
      onLoadNext: onLoadNextPage,
      onSelectPage: onSelectPage,
      previousLabel: l10n.commonPreviousPage,
      currentLabel: l10n.commonPage(state.currentPage),
      nextLabel: nextLabel,
      padding: EdgeInsets.fromLTRB(0, failedPage == null ? 12 : 4, 0, 24),
    );
    if (failedPage == null || state.isLoading || onRetryPage == null) {
      return paginationBar;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: TextButton(
            key: const Key('profile-blog-retry-page-button'),
            onPressed: onRetryPage,
            child: Text(l10n.profileBlogRetryPage(failedPage)),
          ),
        ),
        paginationBar,
      ],
    );
  }
}

class _BlogLoadingBody extends StatelessWidget {
  const _BlogLoadingBody({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
    child: Align(
      alignment: Alignment.topCenter,
      child: DelayedLoadingStatus(label: label),
    ),
  );
}

class _BlogAuthorMetadata extends StatelessWidget {
  const _BlogAuthorMetadata({
    required this.authorKey,
    required this.userId,
    required this.name,
    required this.metadata,
    this.metadataContent,
    this.shouldAllowTap,
  });

  final Key authorKey;
  final String? userId;
  final String? name;
  final String metadata;
  final Widget? metadataContent;
  final bool Function()? shouldAllowTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final native = theme.y300NativeContent;
    final showAuthor = name?.trim().isNotEmpty == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showAuthor)
          ProfileUserLink(
            key: authorKey,
            userId: userId,
            compact: true,
            shouldAllowTap: shouldAllowTap,
            child: Text(
              name!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: native.author,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        if (metadata.isNotEmpty || metadataContent != null) ...[
          if (showAuthor) const SizedBox(height: 2),
          metadataContent ??
              Text(
                metadata,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: native.soft,
                  height: 1.1,
                ),
              ),
        ],
      ],
    );
  }
}

class _ProfileBlogAvatar extends StatelessWidget {
  const _ProfileBlogAvatar({
    required this.imageUrl,
    required this.ownerId,
    required this.userId,
    required this.radius,
    required this.imageReferer,
    this.compact = false,
    this.shouldAllowTap,
  });

  final String? imageUrl;
  final String ownerId;
  final String? userId;
  final double radius;
  final String imageReferer;
  final bool compact;
  final bool Function()? shouldAllowTap;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final url = imageUrl?.trim();
    return ProfileUserLink(
      userId: userId,
      alignment: Alignment.center,
      compact: compact,
      shouldAllowTap: shouldAllowTap,
      child: ForumCachedAvatar(
        imageUrl: url,
        ownerId: ownerId.trim().isEmpty ? (url ?? 'unknown') : ownerId,
        ownerType: ImageCacheOwnerType.profile,
        size: size,
        imageReferer: imageReferer,
      ),
    );
  }
}
