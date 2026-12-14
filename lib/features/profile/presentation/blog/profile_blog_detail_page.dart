part of '../profile_blog_page.dart';

enum _BlogInlineSelectionZone { title, body, comment }

final class _BlogInlineSelectionTarget {
  const _BlogInlineSelectionTarget({
    required this.zone,
    this.commentId,
    required this.accountOwner,
    required this.session,
    this.initialSelectionPosition,
  });

  final _BlogInlineSelectionZone zone;
  final String? commentId;
  final Object accountOwner;
  final Object session;
  final Offset? initialSelectionPosition;

  bool matchesTitle() => zone == _BlogInlineSelectionZone.title;
  bool matchesArticle() => zone == _BlogInlineSelectionZone.body;
  bool matchesComment(String id) =>
      zone == _BlogInlineSelectionZone.comment && commentId == id;
}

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
  _BlogInlineSelectionTarget? _inlineSelectionTarget;
  bool _suppressingSelectionExitTap = false;

  @override
  void initState() {
    super.initState();
    final titleActor = ref.read(blogAccountIdProvider);
    ref.listenManual(blogAccountIdProvider, (_, actor) {
      if (actor != titleActor && _allowInitialTitle) {
        setState(() => _allowInitialTitle = false);
      }
    });
    ref.listenManual(blogMutationBusProvider, (_, owner) {
      final target = _inlineSelectionTarget;
      // Once invalidated by an account change, returning to the same account
      // cannot revive the old inline selection session.
      if (target != null && !identical(owner, target.accountOwner)) {
        setState(() => _inlineSelectionTarget = null);
      }
    });
  }

  @override
  void didUpdateWidget(covariant ProfileBlogDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ownerUserId != widget.ownerUserId ||
        oldWidget.blogId != widget.blogId) {
      _inlineSelectionTarget = null;
    }
  }

  void _enterInlineSelection({
    required _BlogInlineSelectionZone zone,
    required String? commentId,
    required Object accountOwner,
    Offset? initialSelectionPosition,
  }) {
    if (!mounted ||
        !identical(ref.read(blogMutationBusProvider), accountOwner)) {
      return;
    }
    setState(() {
      _inlineSelectionTarget = _BlogInlineSelectionTarget(
        zone: zone,
        commentId: commentId,
        accountOwner: accountOwner,
        session: Object(),
        initialSelectionPosition: initialSelectionPosition,
      );
    });
  }

  bool get _selectionBlocksNavigationTap =>
      _inlineSelectionTarget != null || _suppressingSelectionExitTap;

  void _exitInlineSelection() {
    if (_inlineSelectionTarget == null || !mounted) return;
    _suppressingSelectionExitTap = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _suppressingSelectionExitTap = false;
    });
    setState(() => _inlineSelectionTarget = null);
  }

  bool _isInlineSelectionCurrent() {
    final target = _inlineSelectionTarget;
    return mounted &&
        target != null &&
        identical(ref.read(blogMutationBusProvider), target.accountOwner);
  }

  _BlogInlineSelectionTarget? _resolveActiveSelection(
    UserBlogDetailData? data,
  ) {
    final target = _inlineSelectionTarget;
    if (target == null) return null;
    if (!identical(ref.read(blogMutationBusProvider), target.accountOwner) ||
        data == null) {
      return null;
    }
    final commentId = target.commentId;
    if (commentId != null &&
        !data.comments.any((comment) => comment.commentId == commentId)) {
      return null;
    }
    return target;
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
          builder: (context, state, _) {
            final activeSelection = _resolveActiveSelection(state.data);
            if (_inlineSelectionTarget != null && activeSelection == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted || _inlineSelectionTarget == null) return;
                if (_resolveActiveSelection(controller.value.data) == null) {
                  setState(() => _inlineSelectionTarget = null);
                }
              });
            }
            final selectionWriter = activeSelection == null
                ? null
                : ref.watch(clipboardTextWriterProvider);
            final scaffold = Scaffold(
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
                      onPressed: () {
                        if (_selectionBlocksNavigationTap) return;
                        _openComment(
                          controller,
                          UserBlogCommentAction.add,
                          null,
                        );
                      },
                    ),
                ],
              ),
              body: state.data != null
                  ? ForumPullToRefresh(
                      enabled: activeSelection == null,
                      onRefresh: () {
                        _exitInlineSelection();
                        return controller.refresh();
                      },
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
                            ? () {
                                if (_selectionBlocksNavigationTap) return;
                                _exitInlineSelection();
                                controller.loadNextComments();
                              }
                            : null,
                        onPreviousComments: state.firstCommentPage > 1
                            ? () {
                                if (_selectionBlocksNavigationTap) return;
                                _exitInlineSelection();
                                controller.selectCommentPage(
                                  state.firstCommentPage - 1,
                                );
                              }
                            : null,
                        onShowAllComments: state.query.commentId != null
                            ? () {
                                if (_selectionBlocksNavigationTap) return;
                                _exitInlineSelection();
                                controller.selectCommentPage(1);
                              }
                            : null,
                        isLoading: state.isLoading,
                        isLoadingComments:
                            state.isLoading && state.commentPageRequest != null,
                        onRetryComments:
                            state.failure != null &&
                                state.commentPageRequest != null
                            ? () {
                                if (_selectionBlocksNavigationTap) return;
                                _exitInlineSelection();
                                controller.retryCommentPage();
                              }
                            : null,
                        focusComments: widget.focusComments,
                        linkBaseUri: ref
                            .read(userBlogNavigationProvider)
                            ?.detail(state.query),
                        onOpenLink: (url) {
                          if (_selectionBlocksNavigationTap) return;
                          openBlogContentLink(
                            context,
                            ref,
                            url,
                            baseUri: ref
                                .read(userBlogNavigationProvider)
                                ?.detail(state.query),
                          );
                        },
                        inlineSelection: activeSelection,
                        clipboardTextWriter: selectionWriter,
                        shouldAllowTap: () => !_selectionBlocksNavigationTap,
                        isSelectionCurrent: _isInlineSelectionCurrent,
                        onExitInlineSelection: _exitInlineSelection,
                        onSelectArticleText:
                            (position, accountOwner, selectTitle) =>
                                _enterInlineSelection(
                                  zone: selectTitle
                                      ? _BlogInlineSelectionZone.title
                                      : _BlogInlineSelectionZone.body,
                                  commentId: null,
                                  accountOwner: accountOwner,
                                  initialSelectionPosition: position,
                                ),
                        onSelectCommentText:
                            (commentId, position, accountOwner) =>
                                _enterInlineSelection(
                                  zone: _BlogInlineSelectionZone.comment,
                                  commentId: commentId,
                                  accountOwner: accountOwner,
                                  initialSelectionPosition: position,
                                ),
                      ),
                    )
                  : state.failure == null
                  ? _BlogLoadingBody(label: l10n.profileBlogLoadingBody)
                  : const SizedBox.expand(),
            );
            // Keep PopScope unconditionally mounted so entering or exiting
            // inline selection never remounts the Scaffold and scroll view.
            return PopScope<void>(
              canPop: activeSelection == null,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && activeSelection != null) {
                  _exitInlineSelection();
                }
              },
              child: scaffold,
            );
          },
        ),
      ),
    );
  }

  void _openDisplaySettings() {
    _exitInlineSelection();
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
    _exitInlineSelection();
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
    _exitInlineSelection();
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
    required this.inlineSelection,
    required this.clipboardTextWriter,
    required this.shouldAllowTap,
    required this.isSelectionCurrent,
    required this.onExitInlineSelection,
    required this.onSelectArticleText,
    required this.onSelectCommentText,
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
  final _BlogInlineSelectionTarget? inlineSelection;
  final ClipboardTextWriter? clipboardTextWriter;
  final bool Function() shouldAllowTap;
  final bool Function() isSelectionCurrent;
  final VoidCallback onExitInlineSelection;
  final void Function(
    Offset? globalPosition,
    Object accountOwner,
    bool selectTitle,
  )
  onSelectArticleText;
  final void Function(
    String commentId,
    Offset? globalPosition,
    Object accountOwner,
  )
  onSelectCommentText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const commentsStart = ValueKey('profile-blog-comments-start');
    final hasComments =
        capabilities?.supports(UserBlogDetailCapability.orderedComments) ==
            true &&
        data.comments.isNotEmpty;
    return EInkScrollPager(
      suspendInteractions: inlineSelection != null,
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
                  inlineSelection: inlineSelection,
                  clipboardTextWriter: clipboardTextWriter,
                  shouldAllowTap: shouldAllowTap,
                  isSelectionCurrent: isSelectionCurrent,
                  onExitInlineSelection: onExitInlineSelection,
                  onSelectText: onSelectArticleText,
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
                      inlineSelection: inlineSelection,
                      clipboardTextWriter: clipboardTextWriter,
                      shouldAllowTap: shouldAllowTap,
                      isSelectionCurrent: isSelectionCurrent,
                      onExitInlineSelection: onExitInlineSelection,
                      onSelectText: (position, accountOwner) =>
                          onSelectCommentText(
                            comment.commentId,
                            position,
                            accountOwner,
                          ),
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
    required this.inlineSelection,
    required this.clipboardTextWriter,
    required this.shouldAllowTap,
    required this.isSelectionCurrent,
    required this.onExitInlineSelection,
    required this.onSelectText,
  });

  final UserBlogDetailData data;
  final UserBlogDetailReadCapabilities? capabilities;
  final Y300NativeContentColors palette;
  final String imageReferer;
  final Uri? linkBaseUri;
  final ValueChanged<String> onOpenLink;
  final void Function(UserBlogCommentAction, UserBlogComment?) onComment;
  final ValueChanged<UserBlogAction> onArticleAction;
  final _BlogInlineSelectionTarget? inlineSelection;
  final ClipboardTextWriter? clipboardTextWriter;
  final bool Function() shouldAllowTap;
  final bool Function() isSelectionCurrent;
  final VoidCallback onExitInlineSelection;
  final void Function(
    Offset? globalPosition,
    Object accountOwner,
    bool selectTitle,
  )
  onSelectText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final display = watchBlogDisplayText(ref, BlogContentSource.article(data));
    final accountOwner = ref.watch(blogMutationBusProvider);
    final theme = Theme.of(context);
    final isSelectingTitle = inlineSelection?.matchesTitle() == true;
    final isSelecting = inlineSelection?.matchesArticle() == true;
    final date =
        capabilities?.supports(UserBlogDetailCapability.publishedAtText) == true
        ? display.text(data.publishedAtText ?? '').trim()
        : '';
    return BlogContentActions(
      article: data,
      capabilities: capabilities,
      displayHtml: display.html(data.bodyHtml),
      onComment: onComment,
      onArticleAction: onArticleAction,
      onSelectText: onSelectText,
      onBeforeOpenActions: onExitInlineSelection,
      builder: (onOpenActions) => BlogSurface(
        key: const Key('blog-detail-card'),
        onLongPress: isSelecting || isSelectingTitle
            ? null
            : (details) => onOpenActions(details.globalPosition),
        padding: const EdgeInsets.fromLTRB(
          ForumContentSpacing.postBodyHorizontal,
          ForumContentSpacing.postCardHeaderTop,
          ForumContentSpacing.postBodyHorizontal,
          ForumContentSpacing.postCardSingleBottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onLongPressStart: isSelectingTitle || isSelecting
                  ? null
                  : (details) => onOpenActions(details.globalPosition, true),
              child: ForumInlineSelectionScope(
                key: Key('blog-inline-selection-title-${data.blogId}'),
                active: isSelectingTitle,
                selectionSession: isSelectingTitle
                    ? inlineSelection?.session
                    : null,
                initialSelectionPosition: isSelectingTitle
                    ? inlineSelection?.initialSelectionPosition
                    : null,
                clipboardTextWriter: isSelectingTitle
                    ? clipboardTextWriter
                    : null,
                isCurrent: isSelectionCurrent,
                onExitRequested: onExitInlineSelection,
                child: Text(
                  display.text(data.title),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.brightness == Brightness.dark
                        ? palette.itemTitle
                        : palette.title,
                    fontWeight: FontWeight.w800,
                    height: 1.24,
                  ),
                ),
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
                      shouldAllowTap: shouldAllowTap,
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
                      shouldAllowTap: shouldAllowTap,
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
                                      if (!shouldAllowTap() ||
                                          !context.mounted ||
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
              child: ForumInlineSelectionScope(
                key: Key('blog-inline-selection-article-${data.blogId}'),
                active: isSelecting,
                selectionSession: isSelecting ? inlineSelection?.session : null,
                initialSelectionPosition: isSelecting
                    ? inlineSelection?.initialSelectionPosition
                    : null,
                clipboardTextWriter: isSelecting ? clipboardTextWriter : null,
                isCurrent: isSelectionCurrent,
                onExitRequested: onExitInlineSelection,
                child: ForumHtmlContentView(
                  html: display.html(data.bodyHtml),
                  sourceId: 'profile-blog-${data.blogId}',
                  useSharedReaderFont: true,
                  theme: const ForumHtmlRenderThemeFactory().fromNativeTheme(
                    theme: theme,
                  ),
                  onOpenImage: isSelecting || isSelectingTitle
                      ? (_, _) => onExitInlineSelection()
                      : (sequence, image) => openBlogImageReader(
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
                  onOpenLink: isSelecting || isSelectingTitle
                      ? (_) => onExitInlineSelection()
                      : onOpenLink,
                  linkBaseUri: linkBaseUri,
                ),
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
    required this.inlineSelection,
    required this.clipboardTextWriter,
    required this.shouldAllowTap,
    required this.isSelectionCurrent,
    required this.onExitInlineSelection,
    required this.onSelectText,
  });

  final UserBlogDetailData article;
  final UserBlogComment comment;
  final UserBlogDetailReadCapabilities? capabilities;
  final Y300NativeContentColors palette;
  final String imageReferer;
  final ValueChanged<UserBlogCommentAction> onAction;
  final Uri? linkBaseUri;
  final ValueChanged<String> onOpenLink;
  final _BlogInlineSelectionTarget? inlineSelection;
  final ClipboardTextWriter? clipboardTextWriter;
  final bool Function() shouldAllowTap;
  final bool Function() isSelectionCurrent;
  final VoidCallback onExitInlineSelection;
  final void Function(Offset? globalPosition, Object accountOwner) onSelectText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final display = watchBlogDisplayText(
      ref,
      BlogContentSource.comment(comment),
    );
    final accountOwner = ref.watch(blogMutationBusProvider);
    final isSelecting =
        inlineSelection?.matchesComment(comment.commentId) == true;
    return BlogContentActions(
      article: article,
      comment: comment,
      capabilities: capabilities,
      displayHtml: display.html(comment.bodyHtml),
      onComment: (action, _) => onAction(action),
      onSelectText: (position, owner, _) => onSelectText(position, owner),
      onBeforeOpenActions: onExitInlineSelection,
      builder: (onOpenActions) => BlogSurface(
        onLongPress: isSelecting
            ? null
            : (details) => onOpenActions(details.globalPosition),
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
                    shouldAllowTap: shouldAllowTap,
                  ),
                  const SizedBox(width: 9),
                ],
                Expanded(
                  child: _BlogAuthorMetadata(
                    authorKey: Key('blog-comment-author-${comment.commentId}'),
                    userId: comment.authorUserId,
                    name: comment.authorName,
                    shouldAllowTap: shouldAllowTap,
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
              child: ForumInlineSelectionScope(
                key: Key('blog-inline-selection-comment-${comment.commentId}'),
                active: isSelecting,
                selectionSession: isSelecting ? inlineSelection?.session : null,
                initialSelectionPosition: isSelecting
                    ? inlineSelection?.initialSelectionPosition
                    : null,
                clipboardTextWriter: isSelecting ? clipboardTextWriter : null,
                isCurrent: isSelectionCurrent,
                onExitRequested: onExitInlineSelection,
                child: ForumHtmlContentView(
                  html: display.html(comment.bodyHtml),
                  sourceId: 'profile-blog-comment-${comment.commentId}',
                  useSharedReaderFont: true,
                  theme: const ForumHtmlRenderThemeFactory().fromNativeTheme(
                    theme: theme,
                  ),
                  onOpenImage: isSelecting
                      ? (_, _) => onExitInlineSelection()
                      : (sequence, image) => openBlogImageReader(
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
                  onOpenLink: isSelecting
                      ? (_) => onExitInlineSelection()
                      : onOpenLink,
                  linkBaseUri: linkBaseUri,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
