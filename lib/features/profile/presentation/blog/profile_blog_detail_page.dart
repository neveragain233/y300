part of '../profile_blog_page.dart';

class ProfileBlogDetailPage extends ConsumerStatefulWidget {
  const ProfileBlogDetailPage({
    super.key,
    required this.ownerUserId,
    required this.blogId,
    this.initialTitle,
    this.initialPage = 1,
    this.commentId,
    this.lastCommentPage = false,
    this.focusComments = false,
  });
  final String ownerUserId;
  final String blogId;
  final String? initialTitle;
  final int initialPage;
  final String? commentId;
  final bool lastCommentPage;
  final bool focusComments;

  @override
  ConsumerState<ProfileBlogDetailPage> createState() =>
      _ProfileBlogDetailPageState();
}

class _ProfileBlogDetailPageState extends ConsumerState<ProfileBlogDetailPage> {
  bool _allowInitialTitle = true;

  @override
  void initState() {
    super.initState();
    final titleActor = ref.read(blogAccountIdProvider);
    ref.listenManual(blogAccountIdProvider, (_, actor) {
      if (actor != titleActor && _allowInitialTitle) {
        setState(() => _allowInitialTitle = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = UserBlogDetailQuery(
      ownerUserId: widget.ownerUserId,
      blogId: widget.blogId,
      page: widget.initialPage,
      commentId: widget.commentId,
      lastCommentPage: widget.lastCommentPage,
    );
    final controller = ref.watch(profileBlogDetailProvider((query, this)));
    final palette = Theme.of(context).y300NativeContent;
    final referer = ref.watch(forumImageRefererProvider);
    final l10n = AppLocalizations.of(context);
    return BlogDetailFailureFeedback(
      controller: controller,
      child: BlogHistoryVisitObserver(
        controller: controller,
        child: BlogReadView<UserBlogDetailPageState>(
          key: ObjectKey(controller),
          listenable: controller,
          setActive: controller.setActive,
          builder: (context, state, _) => Scaffold(
            backgroundColor: palette.background,
            appBar: AppPageAppBar(
              titleWidget: BlogDetailTitle(
                data: state.data,
                initialTitle: _allowInitialTitle ? widget.initialTitle : null,
              ),
              actions: [
                if (state.data != null)
                  IconButton(
                    key: const Key('blog-detail-display-settings'),
                    tooltip: l10n.threadHtmlConversionSettings,
                    icon: const Icon(Icons.text_fields),
                    onPressed: _openDisplaySettings,
                  ),
                if (state.data != null &&
                    blogCanReplyToArticle(state.data!, state.capabilities))
                  IconButton(
                    key: const Key('blog-detail-reply'),
                    tooltip: l10n.profileBlogReply,
                    icon: const Icon(Icons.reply),
                    onPressed: () => _openComment(
                      controller,
                      UserBlogCommentAction.add,
                      null,
                    ),
                  ),
              ],
            ),
            body: state.data != null
                ? AppRefreshIndicator(
                    onRefresh: controller.refresh,
                    child: _ProfileBlogDetailContent(
                      data: state.data!,
                      capabilities: state.capabilities,
                      palette: palette,
                      imageReferer: referer,
                      onComment: (action, comment) =>
                          _openComment(controller, action, comment),
                      onArticleAction: _openArticleAction,
                      onLoadNextComments:
                          state.query.commentId == null &&
                              state.data!.commentPagination.hasNext == true
                          ? controller.loadNextComments
                          : null,
                      onPreviousComments: state.firstCommentPage > 1
                          ? () => controller.selectCommentPage(
                              state.firstCommentPage - 1,
                            )
                          : null,
                      onShowAllComments: state.query.commentId != null
                          ? () => controller.selectCommentPage(1)
                          : null,
                      isLoading: state.isLoading,
                      isLoadingComments:
                          state.isLoading && state.commentPageRequest != null,
                      onRetryComments:
                          state.failure != null &&
                              state.commentPageRequest != null
                          ? controller.retryCommentPage
                          : null,
                      focusComments: widget.focusComments,
                      linkBaseUri: ref
                          .read(userBlogNavigationProvider)
                          ?.detail(state.query),
                      onOpenLink: (url) => openBlogContentLink(
                        context,
                        ref,
                        url,
                        baseUri: ref
                            .read(userBlogNavigationProvider)
                            ?.detail(state.query),
                      ),
                    ),
                  )
                : state.failure == null
                ? _BlogLoadingBody(label: l10n.profileBlogLoadingBody)
                : const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  void _openDisplaySettings() {
    unawaited(
      // 面板宿主统一走 showAdaptivePanel：详情页所在区域决定挂载位置，
      // 窄屏仍是底部抽屉，宽屏为本区域的侧面板。
      showAdaptivePanel<void>(
        context: context,
        builder: (_) => const ForumHtmlReaderSettingsSheet(
          key: Key('blog-detail-display-settings-sheet'),
          showConversionControls: false,
          showAuthorStyleControls: false,
          showResetButton: false,
        ),
      ),
    );
  }

  Future<void> _openArticleAction(UserBlogAction action) async {
    if (action == UserBlogAction.edit) {
      await openBlogEditorPage(
        context,
        ref,
        ownerUserId: widget.ownerUserId,
        blogId: widget.blogId,
      );
      return;
    }
    final receipt = await openBlogActionPage(
      context,
      ref,
      ownerUserId: widget.ownerUserId,
      blogId: widget.blogId,
      action: action,
    );
    if (mounted &&
        receipt?.target.action == UserBlogAction.delete &&
        ref.read(blogAccountIdProvider) == receipt?.target.actorUserId) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openComment(
    ProfileBlogDetailController controller,
    UserBlogCommentAction action,
    UserBlogComment? comment,
  ) async {
    final actor = ref.read(blogAccountIdProvider);
    if (actor == null) {
      await Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => const LoginPage()));
      return;
    }
    final receipt = await Navigator.of(context).push<UserBlogCommentReceipt>(
      MaterialPageRoute(
        builder: (_) => BlogCommentPage(
          refreshOrigin: controller.commentRefreshOrigin,
          target: UserBlogCommentTarget(
            actorUserId: actor,
            ownerUserId: widget.ownerUserId,
            blogId: widget.blogId,
            action: action,
            commentId: comment?.commentId,
          ),
        ),
      ),
    );
    if (!mounted ||
        receipt == null ||
        ref.read(blogAccountIdProvider) != actor) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    showTransientSnackBar(context, switch (action) {
      UserBlogCommentAction.add ||
      UserBlogCommentAction.reply => l10n.profileBlogCommentSubmitted,
      UserBlogCommentAction.edit => l10n.profileBlogCommentSaved,
      UserBlogCommentAction.delete => l10n.profileBlogCommentDeleted,
    });
  }
}

class _ProfileBlogDetailContent extends StatelessWidget {
  const _ProfileBlogDetailContent({
    required this.data,
    required this.capabilities,
    required this.palette,
    required this.imageReferer,
    required this.onComment,
    required this.onArticleAction,
    required this.onLoadNextComments,
    required this.onPreviousComments,
    required this.onShowAllComments,
    required this.isLoading,
    required this.isLoadingComments,
    required this.onRetryComments,
    required this.focusComments,
    required this.linkBaseUri,
    required this.onOpenLink,
  });

  final UserBlogDetailData data;
  final UserBlogDetailReadCapabilities? capabilities;
  final Y300NativeContentColors palette;
  final String imageReferer;
  final void Function(UserBlogCommentAction, UserBlogComment?) onComment;
  final ValueChanged<UserBlogAction> onArticleAction;
  final VoidCallback? onLoadNextComments;
  final VoidCallback? onPreviousComments;
  final VoidCallback? onShowAllComments;
  final bool isLoading;
  final bool isLoadingComments;
  final VoidCallback? onRetryComments;
  final bool focusComments;
  final Uri? linkBaseUri;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const commentsStart = ValueKey('profile-blog-comments-start');
    final hasComments =
        capabilities?.supports(UserBlogDetailCapability.orderedComments) ==
            true &&
        data.comments.isNotEmpty;
    return EInkScrollPager(
      child: CustomScrollView(
        key: const Key('profile-blog-detail'),
        physics: const AlwaysScrollableScrollPhysics(),
        // Content above this origin grows upward. Late article image sizes do
        // not move an initial comment target or require a delayed scroll jump.
        center: focusComments && hasComments ? commentsStart : null,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              ForumContentSpacing.pageHorizontal,
              ForumContentSpacing.listTop,
              ForumContentSpacing.pageHorizontal,
              0,
            ),
            sliver: SliverList.list(
              children: [
                _BlogDetailCard(
                  data: data,
                  capabilities: capabilities,
                  palette: palette,
                  imageReferer: imageReferer,
                  linkBaseUri: linkBaseUri,
                  onOpenLink: onOpenLink,
                  onComment: onComment,
                  onArticleAction: onArticleAction,
                ),
              ],
            ),
          ),
          SliverPadding(
            key: commentsStart,
            padding: EdgeInsets.fromLTRB(
              ForumContentSpacing.pageHorizontal,
              hasComments ? 12 : 0,
              ForumContentSpacing.pageHorizontal,
              24,
            ),
            sliver: SliverList.list(
              children: [
                if (hasComments) ...[
                  Text(
                    key: const Key('profile-blog-comments-heading'),
                    AppLocalizations.of(context).profileBlogComments,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: palette.itemTitle,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final comment in data.comments) ...[
                    _CommentCard(
                      key: Key('profile-blog-comment-${comment.commentId}'),
                      article: data,
                      comment: comment,
                      capabilities: capabilities,
                      palette: palette,
                      imageReferer: imageReferer,
                      onAction: (action) => onComment(action, comment),
                      linkBaseUri: linkBaseUri,
                      onOpenLink: onOpenLink,
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
                if (onShowAllComments != null ||
                    onLoadNextComments != null ||
                    onPreviousComments != null ||
                    isLoadingComments ||
                    onRetryComments != null)
                  Wrap(
                    key: const Key('blog-comment-pagination'),
                    spacing: 8,
                    children: [
                      if (onShowAllComments != null)
                        TextButton(
                          onPressed: isLoading ? null : onShowAllComments,
                          child: Text(
                            AppLocalizations.of(context).profileBlogAllComments,
                          ),
                        ),
                      if (onPreviousComments != null)
                        TextButton(
                          onPressed: isLoading ? null : onPreviousComments,
                          child: Text(
                            AppLocalizations.of(context).commonPreviousPage,
                          ),
                        ),
                      if (onLoadNextComments != null ||
                          isLoadingComments ||
                          onRetryComments != null)
                        TextButton(
                          key: onRetryComments == null
                              ? null
                              : const Key('profile-blog-comments-retry'),
                          onPressed: isLoading
                              ? null
                              : onRetryComments ?? onLoadNextComments,
                          child: isLoadingComments
                              ? DelayedLoadingStatus(
                                  label: l10n.profileBlogLoadingComments,
                                  beforeDelay: Text(
                                    l10n.profileBlogMoreComments,
                                  ),
                                )
                              : Text(
                                  onRetryComments == null
                                      ? l10n.profileBlogMoreComments
                                      : l10n.profileBlogRetryComments,
                                ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BlogDetailCard extends ConsumerWidget {
  const _BlogDetailCard({
    required this.data,
    required this.capabilities,
    required this.palette,
    required this.imageReferer,
    required this.linkBaseUri,
    required this.onOpenLink,
    required this.onComment,
    required this.onArticleAction,
  });

  final UserBlogDetailData data;
  final UserBlogDetailReadCapabilities? capabilities;
  final Y300NativeContentColors palette;
  final String imageReferer;
  final Uri? linkBaseUri;
  final ValueChanged<String> onOpenLink;
  final void Function(UserBlogCommentAction, UserBlogComment?) onComment;
  final ValueChanged<UserBlogAction> onArticleAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final display = watchBlogDisplayText(ref, BlogContentSource.article(data));
    final accountOwner = ref.watch(blogMutationBusProvider);
    final theme = Theme.of(context);
    final date =
        capabilities?.supports(UserBlogDetailCapability.publishedAtText) == true
        ? display.text(data.publishedAtText ?? '').trim()
        : '';
    return BlogContentActions(
      article: data,
      capabilities: capabilities,
      displayHtml: display.html(data.bodyHtml),
      imageReferer: imageReferer,
      linkBaseUri: linkBaseUri,
      onComment: onComment,
      onArticleAction: onArticleAction,
      builder: (onOpenActions) => BlogSurface(
        key: const Key('blog-detail-card'),
        onLongPress: onOpenActions,
        padding: const EdgeInsets.fromLTRB(
          ForumContentSpacing.postBodyHorizontal,
          ForumContentSpacing.postCardHeaderTop,
          ForumContentSpacing.postBodyHorizontal,
          ForumContentSpacing.postCardSingleBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              display.text(data.title),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.brightness == Brightness.dark
                    ? palette.itemTitle
                    : palette.title,
                fontWeight: FontWeight.w800,
                height: 1.24,
              ),
            ),
            const SizedBox(height: 11),
            BlogDetailHeader(
              viewCount:
                  capabilities?.supports(UserBlogDetailCapability.viewCount) ==
                      true
                  ? data.viewCount
                  : null,
              commentCount:
                  capabilities?.supports(
                        UserBlogDetailCapability.commentCount,
                      ) ==
                      true
                  ? data.commentCount
                  : null,
              author: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (capabilities?.supports(
                        UserBlogDetailCapability.avatarReference,
                      ) ==
                      true) ...[
                    _ProfileBlogAvatar(
                      imageUrl: data.avatarUrl,
                      ownerId: data.ownerUserId,
                      userId: data.ownerUserId,
                      radius: 17,
                      imageReferer: imageReferer,
                      compact: true,
                    ),
                    const SizedBox(width: 9),
                  ],
                  Expanded(
                    child: _BlogAuthorMetadata(
                      authorKey: const Key('blog-detail-author'),
                      userId: data.ownerUserId,
                      name:
                          capabilities?.supports(
                                UserBlogDetailCapability.author,
                              ) ==
                              true
                          ? data.authorName
                          : null,
                      metadata: date,
                      metadataContent:
                          date.isNotEmpty || data.categoryLinks.isNotEmpty
                          ? BlogDetailMetadata(
                              date: date,
                              categories: [
                                for (final category in data.categoryLinks)
                                  BlogDetailCategoryLink(
                                    key: ValueKey(category.query),
                                    label: display.text(category.name),
                                    onTap: () {
                                      if (!context.mounted ||
                                          ModalRoute.of(context)?.isCurrent ==
                                              false) {
                                        return;
                                      }
                                      Navigator.of(context).push<void>(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ProfileBlogPage.fromQuery(
                                                category.query,
                                              ),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ForumContentSpacing.postCardBodyTop),
            DefaultTextStyle.merge(
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: palette.body, height: 1.5),
              child: ForumHtmlContentView(
                html: display.html(data.bodyHtml),
                sourceId: 'profile-blog-${data.blogId}',
                useSharedReaderFont: true,
                theme: const ForumHtmlRenderThemeFactory().fromNativeTheme(
                  theme: theme,
                ),
                onOpenImage: (sequence, image) => openBlogImageReader(
                  context,
                  ref,
                  accountOwner: accountOwner,
                  sequence: sequence,
                  image: image,
                  cacheOwnerId: data.blogId,
                  referer: imageReferer,
                ),
                imageReferer: imageReferer,
                imageCacheOwnerId: data.blogId,
                contentImageKind: ForumImageKind.blogInline,
                onOpenLink: onOpenLink,
                linkBaseUri: linkBaseUri,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentCard extends ConsumerWidget {
  const _CommentCard({
    super.key,
    required this.article,
    required this.comment,
    required this.capabilities,
    required this.palette,
    required this.imageReferer,
    required this.onAction,
    required this.linkBaseUri,
    required this.onOpenLink,
  });

  final UserBlogDetailData article;
  final UserBlogComment comment;
  final UserBlogDetailReadCapabilities? capabilities;
  final Y300NativeContentColors palette;
  final String imageReferer;
  final ValueChanged<UserBlogCommentAction> onAction;
  final Uri? linkBaseUri;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final display = watchBlogDisplayText(
      ref,
      BlogContentSource.comment(comment),
    );
    final accountOwner = ref.watch(blogMutationBusProvider);
    return BlogContentActions(
      article: article,
      comment: comment,
      capabilities: capabilities,
      displayHtml: display.html(comment.bodyHtml),
      imageReferer: imageReferer,
      linkBaseUri: linkBaseUri,
      onComment: (action, _) => onAction(action),
      builder: (onOpenActions) => BlogSurface(
        onLongPress: onOpenActions,
        padding: const EdgeInsets.fromLTRB(
          ForumContentSpacing.postBodyHorizontal,
          ForumContentSpacing.postCardHeaderTop,
          ForumContentSpacing.postBodyHorizontal,
          ForumContentSpacing.postCardSingleBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (capabilities?.supports(
                      UserBlogDetailCapability.commentAvatarReference,
                    ) ==
                    true) ...[
                  _ProfileBlogAvatar(
                    imageUrl: comment.avatarUrl,
                    ownerId: comment.authorUserId ?? comment.authorName,
                    userId: comment.authorUserId,
                    radius: 17,
                    imageReferer: imageReferer,
                    compact: true,
                  ),
                  const SizedBox(width: 9),
                ],
                Expanded(
                  child: _BlogAuthorMetadata(
                    authorKey: Key('blog-comment-author-${comment.commentId}'),
                    userId: comment.authorUserId,
                    name: comment.authorName,
                    metadata:
                        capabilities?.supports(
                                  UserBlogDetailCapability
                                      .commentPublishedAtText,
                                ) ==
                                true &&
                            comment.publishedAtText != null
                        ? display.text(comment.publishedAtText!)
                        : '',
                  ),
                ),
              ],
            ),
            const SizedBox(height: ForumContentSpacing.postCardBodyTop),
            DefaultTextStyle.merge(
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: palette.body, height: 1.5),
              child: ForumHtmlContentView(
                html: display.html(comment.bodyHtml),
                sourceId: 'profile-blog-comment-${comment.commentId}',
                useSharedReaderFont: true,
                theme: const ForumHtmlRenderThemeFactory().fromNativeTheme(
                  theme: theme,
                ),
                onOpenImage: (sequence, image) => openBlogImageReader(
                  context,
                  ref,
                  accountOwner: accountOwner,
                  sequence: sequence,
                  image: image,
                  cacheOwnerId: comment.commentId,
                  referer: imageReferer,
                ),
                imageReferer: imageReferer,
                imageCacheOwnerId: comment.commentId,
                contentImageKind: ForumImageKind.blogInline,
                onOpenLink: onOpenLink,
                linkBaseUri: linkBaseUri,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
