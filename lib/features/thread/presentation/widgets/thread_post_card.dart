part of 'thread_detail_widgets.dart';

/// Reusable native post card for comment and standalone surfaces.
///
/// Hosts provide interaction policy and HTML image/layout hooks through
/// [ThreadPostRenderContext]; no semantic render plan is built for the card.
class ThreadPostCard extends StatelessWidget {
  const ThreadPostCard({
    super.key,
    required this.post,
    this.state,
    this.highlighted = false,
    required this.imageReferer,
    this.onOpenAuthorProfile,
    this.onCopyActionUrl,
    this.onOpenPostLink,
    this.onOpenPostImages,
    this.onTogglePollOption,
    this.onSubmitPollVote,
    this.onLoadAllRatings,
    required this.palette,
    this.onOpenCommentAuthorProfile,
    this.onOpenRatingAuthorProfile,
    this.onOpenPostActions,
    this.onOpenPostActionsWithTrigger,
    this.inlineSelectionTarget,
    this.onExitInlineSelection,
    this.blocksSelectionExitTap,
    this.onOpenSelectedPostLink,
    this.isSelectionCurrent,
    this.clipboardTextWriter,
    this.onOpenPollOptionActions,
    this.interactionPolicy = const ThreadPostCardInteractionPolicy.full(),
    this.avatarFallbackPolicy = ForumAvatarFallbackPolicy.neutralSurface,
    this.renderContext,
    this.showBody = true,
    this.ratingsViewState,
    this.ratingsExpanded,
    this.onRatingsExpansionChanged,
    this.commentsExpanded,
    this.onCommentsExpansionChanged,
  });

  final bool showBody;
  final ThreadPostRatingsViewState? ratingsViewState;
  final bool? ratingsExpanded;
  final ValueChanged<bool>? onRatingsExpansionChanged;
  final bool? commentsExpanded;
  final ValueChanged<bool>? onCommentsExpansionChanged;
  final ThreadPost post;
  final ThreadDetailPageState? state;
  final bool highlighted;
  final String? imageReferer;
  final ValueChanged<ThreadPost>? onOpenAuthorProfile;
  final void Function(String label, String url)? onCopyActionUrl;
  final ValueChanged<String>? onOpenPostLink;
  final void Function(ThreadPost post, ThreadImageOpenRequest request)?
  onOpenPostImages;
  final void Function(ThreadPoll poll, ThreadPollOption option)?
  onTogglePollOption;
  final ValueChanged<ThreadPoll>? onSubmitPollVote;
  final ValueChanged<ThreadPost>? onLoadAllRatings;
  final ThreadDetailNativePalette palette;
  final ValueChanged<ThreadPostCommentEntry>? onOpenCommentAuthorProfile;
  final ValueChanged<ThreadPostRating>? onOpenRatingAuthorProfile;
  final ValueChanged<(ThreadPost, Offset)>? onOpenPostActions;
  final ValueChanged<ThreadPostActionTrigger>? onOpenPostActionsWithTrigger;
  final ThreadInlineSelectionTarget? inlineSelectionTarget;
  final VoidCallback? onExitInlineSelection;
  final bool Function()? blocksSelectionExitTap;
  final ForumSelectionLinkOpener? onOpenSelectedPostLink;
  final bool Function()? isSelectionCurrent;
  final ClipboardTextWriter? clipboardTextWriter;
  final ThreadPollOptionActionCallback? onOpenPollOptionActions;
  final ThreadPostCardInteractionPolicy interactionPolicy;
  final ForumAvatarFallbackPolicy avatarFallbackPolicy;
  final ThreadPostRenderContext? renderContext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final renderContext = this.renderContext;
    final detailState = state;
    final resolvedPalette = renderContext?.palette ?? palette;
    final renderOwner = renderContext?.renderOwnerFor(post) ?? detailState?.tid;
    final threadId = renderOwner == null || renderOwner.trim().isEmpty
        ? post.pid
        : renderOwner;
    final contextualReferer = renderContext?.imageRefererFor(post).trim();
    final resolvedImageReferer = contextualReferer?.isNotEmpty == true
        ? contextualReferer!
        : (detailState?.desktopUrl?.trim().isNotEmpty == true
              ? detailState!.desktopUrl!.trim()
              : imageReferer);
    final authorProfileCallback = interactionPolicy.allowAuthorProfile
        ? onOpenAuthorProfile
        : null;
    final postActionCallback = interactionPolicy.allowPostActions
        ? onOpenPostActions
        : null;
    final postActionTriggerCallback = interactionPolicy.allowPostActions
        ? onOpenPostActionsWithTrigger
        : null;
    void openPostActionTrigger(ThreadPostActionTrigger trigger) {
      if (postActionTriggerCallback != null) {
        postActionTriggerCallback(trigger);
        return;
      }
      postActionCallback?.call((
        trigger.post,
        trigger.globalPosition ?? Offset.zero,
      ));
    }

    final hasPostActions =
        postActionTriggerCallback != null || postActionCallback != null;
    final isSelectingTitle =
        inlineSelectionTarget?.matchesTitle(post.pid) == true;
    final isSelectingBody =
        inlineSelectionTarget?.matchesBody(post.pid) == true;
    final isSelectingComments =
        inlineSelectionTarget?.matchesComments(post.pid) == true;
    final isSelectingRatings =
        inlineSelectionTarget?.matchesRatings(post.pid) == true;
    final isSelectingAny =
        isSelectingTitle ||
        isSelectingBody ||
        isSelectingComments ||
        isSelectingRatings;
    final commentAuthorProfileCallback =
        interactionPolicy.allowCommentAuthorProfile
        ? onOpenCommentAuthorProfile
        : null;
    final ratingAuthorProfileCallback =
        interactionPolicy.allowRatingAuthorProfile
        ? onOpenRatingAuthorProfile
        : null;
    final imageOpenCallback = interactionPolicy.allowImageOpen
        ? onOpenPostImages
        : null;
    final linkCallback = interactionPolicy.allowPostLinks
        ? (onOpenPostLink ?? _ignoreLink)
        : _ignoreLink;
    ThreadPostHtmlFirstImageFallback? imageFallback;
    if (interactionPolicy.allowImageFallbackCopy && onCopyActionUrl != null) {
      imageFallback = (post, request) {
        onCopyActionUrl?.call(
          '${post.number}# ${l10n.threadDetailImageLink}',
          request.url,
        );
      };
    }
    final card = Container(
      key: Key('thread-post-card-${post.pid}'),
      margin: const EdgeInsets.only(bottom: ForumContentSpacing.postCardGap),
      padding: const EdgeInsets.fromLTRB(
        ForumContentSpacing.postBodyHorizontal,
        ForumContentSpacing.postCardHeaderTop,
        ForumContentSpacing.postBodyHorizontal,
        ForumContentSpacing.postCardSingleBottom,
      ),
      decoration: highlighted
          ? _highlightedCardDecoration(
              resolvedPalette,
              eInk: EInkModeScope.of(context),
            )
          : _cardDecoration(resolvedPalette, eInk: EInkModeScope.of(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (post.isFirst && detailState != null) ...[
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onLongPressStart: !hasPostActions || isSelectingTitle
                  ? null
                  : (details) => openPostActionTrigger(
                      ThreadPostActionTrigger(
                        post: post,
                        zone: ThreadPostSelectionZone.title,
                        globalPosition: details.globalPosition,
                      ),
                    ),
              child: ForumInlineSelectionScope(
                active: isSelectingTitle,
                selectionSession: isSelectingTitle
                    ? inlineSelectionTarget?.session
                    : null,
                initialSelectionPosition: isSelectingTitle
                    ? inlineSelectionTarget?.initialSelectionPosition
                    : null,
                clipboardTextWriter: isSelectingTitle
                    ? clipboardTextWriter
                    : null,
                isCurrent: isSelectionCurrent,
                onExitRequested: onExitInlineSelection,
                child: _FirstPostThreadSummary(
                  subject: detailState.subject,
                  palette: resolvedPalette,
                ),
              ),
            ),
            const SizedBox(height: 11),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ThreadAuthorAvatar(
                key: Key('thread-author-avatar-${post.pid}'),
                author: post.author,
                authorId: post.authorId,
                avatarUrl: post.avatarUrl,
                imageReferer: resolvedImageReferer,
                avatarFallbackPolicy: avatarFallbackPolicy,
                onTap:
                    post.authorId.trim().isEmpty ||
                        authorProfileCallback == null
                    ? null
                    : () => authorProfileCallback(post),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _PostHeader(
                  post: post,
                  palette: resolvedPalette,
                  viewsLabel: post.isFirst && detailState != null
                      ? detailState.views.toString()
                      : null,
                  repliesLabel: post.isFirst && detailState != null
                      ? detailState.replies.toString()
                      : null,
                  onOpenAuthorProfile:
                      post.authorId.trim().isEmpty ||
                          authorProfileCallback == null
                      ? null
                      : () => authorProfileCallback(post),
                ),
              ),
            ],
          ),
          if (showBody) ...[
            const SizedBox(height: 8),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onLongPressStart: !hasPostActions || isSelectingBody
                  ? null
                  : (details) => openPostActionTrigger(
                      ThreadPostActionTrigger(
                        post: post,
                        zone: ThreadPostSelectionZone.body,
                        globalPosition: details.globalPosition,
                      ),
                    ),
              child: DefaultTextStyle.merge(
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: resolvedPalette.bodyText, height: 1.5),
                child: ThreadInlineBodySelectionScope(
                  active: isSelectingBody,
                  displayHtml: post.message,
                  selectionSession: isSelectingBody
                      ? inlineSelectionTarget?.session
                      : null,
                  initialSelectionPosition: isSelectingBody
                      ? inlineSelectionTarget?.initialSelectionPosition
                      : null,
                  onOpenSelectedPostLink: onOpenSelectedPostLink,
                  isCurrent: isSelectionCurrent,
                  onExitRequested: onExitInlineSelection,
                  child: ThreadPostHtmlBody(
                    key: Key('thread-post-${post.pid}'),
                    post: post,
                    threadId: threadId,
                    imageReferer: resolvedImageReferer ?? '',
                    onOpenPostLink: isSelectingBody
                        ? (_) => onExitInlineSelection?.call()
                        : linkCallback,
                    onOpenPostImage: imageOpenCallback == null
                        ? null
                        : isSelectingBody
                        ? (_, _) => onExitInlineSelection?.call()
                        : imageOpenCallback,
                    theme: const ForumHtmlRenderThemeFactory()
                        .fromThreadPalette(
                          palette: resolvedPalette,
                          brightness: Theme.of(context).brightness,
                        ),
                    onImageFallback: imageFallback == null
                        ? null
                        : isSelectingBody
                        ? (_, _) => onExitInlineSelection?.call()
                        : imageFallback,
                    onImageDiagnostics: renderContext?.onImageDiagnostics,
                    bodyPresentation: renderContext?.bodyPresentationFor?.call(
                      post,
                    ),
                    imageViewportCoordinator:
                        renderContext?.imageViewportCoordinator,
                    onImageLayoutShift: renderContext?.onImageLayoutShift,
                    imageFallbackAspectRatioFor:
                        renderContext?.imageFallbackAspectRatioFor == null
                        ? null
                        : (spec, request) =>
                              renderContext!.imageFallbackAspectRatioFor!(
                                post,
                                spec,
                                request,
                              ),
                    onBlockImageResolved:
                        renderContext?.onBlockImageResolved == null
                        ? null
                        : (spec, request, size) =>
                              renderContext!.onBlockImageResolved!(
                                post,
                                spec,
                                request,
                                size,
                              ),
                  ),
                ),
              ),
            ),
          ],
          if (showBody && post.poll != null && interactionPolicy.showPoll) ...[
            const SizedBox(height: 10),
            ThreadPollCard(
              imageOwnerId: detailState?.tid ?? 'post:${post.pid}',
              imageReferer: resolvedImageReferer,
              poll: post.poll!,
              onLongPressOption:
                  interactionPolicy.allowPostActions &&
                      onOpenPollOptionActions != null
                  ? (option, point) =>
                        onOpenPollOptionActions!(post, option, point)
                  : null,
              selectedOptionIds:
                  detailState?.selectedPollOptionIds ?? const <String>{},
              isSubmitting: detailState?.isPollVoteSubmitting ?? false,
              commandAvailable: detailState?.pollVoteCommandAvailable ?? false,
              hint: detailState?.pollVoteHint,
              notice: detailState?.pollVoteNotice,
              onToggleOption: (option) =>
                  onTogglePollOption?.call(post.poll!, option),
              onSubmit: () => onSubmitPollVote?.call(post.poll!),
              palette: resolvedPalette,
            ),
          ],
          if (post.comments.isNotEmpty && interactionPolicy.showComments) ...[
            const SizedBox(height: 10),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onLongPressStart: !hasPostActions || isSelectingComments
                  ? null
                  : (details) => openPostActionTrigger(
                      ThreadPostActionTrigger(
                        post: post,
                        zone: ThreadPostSelectionZone.comments,
                        globalPosition: details.globalPosition,
                      ),
                    ),
              child: ForumInlineSelectionScope(
                active: isSelectingComments,
                selectionSession: isSelectingComments
                    ? inlineSelectionTarget?.session
                    : null,
                initialSelectionPosition: isSelectingComments
                    ? inlineSelectionTarget?.initialSelectionPosition
                    : null,
                clipboardTextWriter: isSelectingComments
                    ? clipboardTextWriter
                    : null,
                isCurrent: isSelectionCurrent,
                onExitRequested: onExitInlineSelection,
                child: ThreadPostCommentSection(
                  comments: post.comments,
                  imageReferer: resolvedImageReferer,
                  palette: resolvedPalette,
                  onOpenAuthorProfile: isSelectingComments
                      ? null
                      : commentAuthorProfileCallback,
                  expanded: isSelectingComments
                      ? (commentsExpanded ?? true)
                      : commentsExpanded,
                  onExpansionChanged: isSelectingComments
                      ? (_) => onExitInlineSelection?.call()
                      : (expanded) {
                          if (blocksSelectionExitTap?.call() == true) return;
                          onCommentsExpansionChanged?.call(expanded);
                        },
                ),
              ),
            ),
          ],
          if (post.ratingSummary != null && interactionPolicy.showRating) ...[
            const SizedBox(height: 10),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onLongPressStart: !hasPostActions || isSelectingRatings
                  ? null
                  : (details) => openPostActionTrigger(
                      ThreadPostActionTrigger(
                        post: post,
                        zone: ThreadPostSelectionZone.ratings,
                        globalPosition: details.globalPosition,
                      ),
                    ),
              child: ForumInlineSelectionScope(
                active: isSelectingRatings,
                selectionSession: isSelectingRatings
                    ? inlineSelectionTarget?.session
                    : null,
                initialSelectionPosition: isSelectingRatings
                    ? inlineSelectionTarget?.initialSelectionPosition
                    : null,
                clipboardTextWriter: isSelectingRatings
                    ? clipboardTextWriter
                    : null,
                isCurrent: isSelectionCurrent,
                onExitRequested: onExitInlineSelection,
                child: ThreadPostRatingSection(
                  summary: post.ratingSummary!,
                  expanded: isSelectingRatings
                      ? (ratingsExpanded ?? true)
                      : ratingsExpanded,
                  onExpansionChanged: isSelectingRatings
                      ? (_) => onExitInlineSelection?.call()
                      : (expanded) {
                          if (blocksSelectionExitTap?.call() == true) return;
                          onRatingsExpansionChanged?.call(expanded);
                        },
                  viewState:
                      ratingsViewState ??
                      detailState?.ratingsByPostId[post.pid.trim()] ??
                      const ThreadPostRatingsViewState.idle(),
                  palette: resolvedPalette,
                  onLoadAllRatings:
                      isSelectingRatings || onLoadAllRatings == null
                      ? null
                      : () => onLoadAllRatings!(post),
                  onOpenAuthorProfile: isSelectingRatings
                      ? null
                      : ratingAuthorProfileCallback,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    if (!hasPostActions) {
      return card;
    }
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPressStart: isSelectingAny
          ? null
          : (details) => openPostActionTrigger(
              ThreadPostActionTrigger(
                post: post,
                zone: ThreadPostSelectionZone.body,
                globalPosition: details.globalPosition,
              ),
            ),
      child: card,
    );
  }

  static void _ignoreLink(String _) {}
}

class _FirstPostThreadSummary extends StatelessWidget {
  const _FirstPostThreadSummary({
    super.key,
    required this.subject,
    required this.palette,
  });

  final String subject;
  final ThreadDetailNativePalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      key: const Key('thread-detail-first-post-summary'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subject.isNotEmpty ? subject : l10n.threadDetailTitle,
          style: textTheme.headlineSmall?.copyWith(
            color: palette.title,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _PostHeader extends StatelessWidget {
  const _PostHeader({
    required this.post,
    required this.palette,
    this.viewsLabel,
    this.repliesLabel,
    this.onOpenAuthorProfile,
  });

  final ThreadPost post;
  final ThreadDetailNativePalette palette;
  final String? viewsLabel;
  final String? repliesLabel;
  final VoidCallback? onOpenAuthorProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final views = viewsLabel?.trim();
    final replies = repliesLabel?.trim();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: onOpenAuthorProfile,
                  child: Text(
                    post.author.isNotEmpty
                        ? post.author
                        : l10n.threadDetailAnonymous,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      color: palette.author,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (post.dateline.trim().isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  post.dateline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: palette.softText,
                    height: 1.1,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Wrap(
          spacing: 6,
          runSpacing: 5,
          alignment: WrapAlignment.end,
          children: [
            if (views != null && views.isNotEmpty)
              ThreadMetricPill(
                icon: Icons.visibility_outlined,
                label: views,
                palette: palette,
              ),
            if (replies != null && replies.isNotEmpty)
              ThreadMetricPill(
                icon: Icons.forum_outlined,
                label: replies,
                palette: palette,
              ),
            ThreadPill(label: '${post.number}#', palette: palette),
          ],
        ),
      ],
    );
  }
}
