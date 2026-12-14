import 'package:y300/shared/widgets/network_content_reveal.dart';

import 'dart:async';

import 'package:y300/features/messages/application/message_channel_access_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';
import 'package:y300/app/theme/app_theme_semantics.dart';
import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/core/network/yamibo_forum_transport_providers.dart';
import 'package:y300/features/profile/data/providers/friend_read_providers.dart';
import 'package:y300/features/profile/presentation/blog/blog_read_view.dart';
import 'package:y300/features/profile/presentation/friends/friend_action_sheet.dart';
import 'package:y300/features/profile/presentation/friends/friend_list_row.dart';
import 'package:y300/features/profile/presentation/friends/friend_read_status.dart';
import 'package:y300/features/profile/presentation/friends/my_friends_controller.dart';
import 'package:y300/features/profile/presentation/friends/my_friends_scope_pager.dart';
import 'package:y300/features/auth/application/verified_session_owner.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_status_views.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/shared/widgets/app_popup_menu.dart';
import 'package:y300/shared/services/localized_error_summary.dart';
import 'package:y300/shared/widgets/app_confirm_dialog.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
import 'package:y300/shared/widgets/feed_pagination_scroll_controller.dart';
import 'package:y300/shared/widgets/forum_pull_to_refresh.dart';
import 'package:y300/shared/widgets/native_pagination_bar.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';

typedef FriendLinkOpener = void Function(BuildContext context, String url);
typedef FriendConversationOpener = void Function(
  BuildContext context,
  ForumConversationTarget target,
  String title,
);

class MyFriendsPage extends ConsumerStatefulWidget {
  const MyFriendsPage({
    super.key,
    required this.onOpenLink,
    required this.onOpenConversation,
    this.isActive = true,
    this.initialScope = ForumFriendFeedScope.friends,
    this.initialPage = 1,
  }) : assert(initialPage >= 1);

  final FriendLinkOpener onOpenLink;
  final FriendConversationOpener onOpenConversation;
  final bool isActive;
  final ForumFriendFeedScope initialScope;
  final int initialPage;

  @override
  ConsumerState<MyFriendsPage> createState() => _MyFriendsPageState();
}

class _MyFriendsPageState extends ConsumerState<MyFriendsPage> {
  bool _openingActions = false;

  MyFriendsPageArgs get _args => MyFriendsPageArgs(
    routeOwner: this,
    initialScope: widget.initialScope,
    initialPage: widget.initialPage,
  );

  bool _ownsController(MyFriendsController controller) =>
      mounted &&
      widget.isActive &&
      controller.isCurrentOwner &&
      ref.read(verifiedSessionOwnerProvider) == controller.owner &&
      identical(ref.read(myFriendsControllerProvider(_args)), controller);

  bool _current(
    MyFriendsController controller, [
    ForumFriendFeedScope? scope,
  ]) =>
      _ownsController(controller) &&
      (ModalRoute.isCurrentOf(context) ?? true) &&
      (scope == null || controller.value.query.scope == scope);

  ForumFriendFeedItem? _boundItem(
    MyFriendsController controller,
    FriendActionTarget target, {
    bool requireCurrentRoute = true,
  }) {
    if (!_ownsController(controller) || controller.owner != target.owner) {
      return null;
    }
    final route = ModalRoute.of(context);
    if (route?.isActive == false ||
        (requireCurrentRoute && route?.isCurrent == false)) {
      return null;
    }
    final state = controller.value;
    if (state.query.scope != target.scope || state.currentPage != target.page) {
      return null;
    }
    for (final item in state.data?.items ?? const <ForumFriendFeedItem>[]) {
      if (item.userId == target.userId &&
          RegExp(r'^[1-9]\d*$').hasMatch(item.userId)) {
        return item;
      }
    }
    return null;
  }

  void _openMessage(MyFriendsController controller, FriendActionTarget target) {
    final item = _boundItem(controller, target);
    if (item == null || ref.read(messageChannelDisabledProvider)) return;
    widget.onOpenConversation(
      context,
      ForumConversationTarget.direct(item.userId),
      item.username,
    );
  }

  Future<void> _showActions(
    MyFriendsController controller,
    FriendActionTarget target,
    Offset position,
  ) async {
    if (_openingActions || _boundItem(controller, target) == null) return;
    _openingActions = true;
    try {
      final action = await showAppPointMenuBuilder<FriendAction>(
        context: context,
        position: position,
        builder: (_, menu) => FriendActionSheet(
          menu: menu,
          target: target,
          controller: controller,
          // Covering the originating route is expected while its sheet is open.
          isTargetAttached: () =>
              _boundItem(controller, target, requireCurrentRoute: false) !=
              null,
        ),
      );
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _boundItem(controller, target) == null) return;
      switch (action) {
        case FriendAction.message:
          _openMessage(controller, target);
        case FriendAction.remove:
          await _removeFriend(controller, target);
        case null:
          return;
      }
    } finally {
      _openingActions = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = Theme.of(context).y300NativeContent;
    final owner = ref.watch(verifiedSessionOwnerProvider);
    final messagesEnabled = !ref.watch(messageChannelDisabledProvider);
    final appBar = AppPageAppBar(
      scrollToTop: true,
      title: l10n.profileMyFriendsTitle,
    );
    if (owner == null) {
      return Scaffold(
        key: const Key('my-friends-page'),
        backgroundColor: palette.background,
        appBar: appBar,
        body: const FriendLoginPrompt(),
      );
    }
    final controller = ref.watch(myFriendsControllerProvider(_args));
    final referer = ref.watch(forumImageRefererProvider);
    return BlogReadView<MyFriendsPageState>(
      key: ObjectKey(controller),
      listenable: controller,
      setActive: controller.setActive,
      isActive: widget.isActive,
      builder: (context, state, _) => Scaffold(
        key: const Key('my-friends-page'),
        backgroundColor: palette.background,
        appBar: appBar,
        body: MyFriendsScopePager(
          key: ObjectKey(controller),
          selectedScope: state.query.scope,
          onSelected: (scope) {
            if (_current(controller)) {
              unawaited(controller.selectScope(scope));
            }
          },
          pageBuilder: (context, scope) {
            final scopeState = controller.stateForScope(scope);
            FriendActionTarget target(ForumFriendFeedItem item) =>
                FriendActionTarget(
                  owner: owner,
                  scope: scope,
                  page: scopeState.currentPage,
                  userId: item.userId,
                );
            return _FriendsFeed(
              controller: controller,
              state: scopeState,
              messagesEnabled: messagesEnabled,
              imageReferer: referer,
              isActive: widget.isActive && state.query.scope == scope,
              listKey: PageStorageKey('my-friends-list-${scope.name}:$owner'),
              onOpenLink: (item) {
                final current = _boundItem(controller, target(item));
                final profileUrl = current?.profileUrl;
                if (profileUrl != null && profileUrl.isNotEmpty) {
                  widget.onOpenLink(context, profileUrl);
                }
              },
              onShowActions: (item, position) =>
                  _showActions(controller, target(item), position),
            );
          },
        ),
      ),
    );
  }

  Future<void> _removeFriend(
    MyFriendsController controller,
    FriendActionTarget target,
  ) async {
    final item = _boundItem(controller, target);
    if (item == null ||
        target.scope != ForumFriendFeedScope.friends ||
        !item.canRemove ||
        controller.value.isLoading ||
        controller.value.isRemoving ||
        controller.value.unverifiedRemovalUserIds.contains(item.userId)) {
      return;
    }
    final owner = controller.owner;
    if (owner == null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmRemoveFriend(owner, item.username);
    // The dialog route must be removed before active-route ownership resumes.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !confirmed) return;
    final current = _boundItem(controller, target);
    if (current == null ||
        !current.canRemove ||
        controller.value.isLoading ||
        controller.value.isRemoving ||
        controller.value.unverifiedRemovalUserIds.contains(current.userId)) {
      return;
    }
    final result = await controller.removeFriend(current.userId);
    if (!mounted) return;
    if (!_current(controller)) return;
    if (result is DataCommandOutcomeUnknown<ForumFriendRemovalReceipt>) return;
    final message = result is DataCommandApplied<ForumFriendRemovalReceipt>
        ? l10n.profileFriendsRemoved
        : LocalizedErrorSummary.resolve(l10n, result);
    showTransientSnackBar(context, message);
  }

  /// 账号会话变化必须在确认生效前关闭旧确认框，命令仍由调用方复核归属。
  Future<bool> _confirmRemoveFriend(
    VerifiedSessionOwner owner,
    String username,
  ) async {
    final l10n = AppLocalizations.of(context);
    var dialogOpen = true;
    final session = ref.listenManual(verifiedSessionOwnerProvider, (_, next) {
      if (!dialogOpen || next == owner) return;
      // Provider notifications can arrive while the page is building; defer
      // the route change to the frame that follows.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !dialogOpen) return;
        dialogOpen = false;
        Navigator.of(context).pop(false);
      });
    });
    try {
      return await showAppConfirmDialog(
        context: context,
        title: l10n.profileFriendRemoveTitle,
        message: l10n.profileFriendRemoveBody(username),
        confirmLabel: l10n.profileFriendsRemove,
        cancelLabel: l10n.commonCancel,
        destructive: true,
        confirmKey: const Key('my-friends-remove-confirm'),
        cancelKey: const Key('my-friends-remove-cancel'),
      );
    } finally {
      dialogOpen = false;
      session.close();
    }
  }
}

class _FriendsFeed extends StatefulWidget {
  const _FriendsFeed({
    required this.controller,
    required this.state,
    required this.imageReferer,
    required this.isActive,
    required this.listKey,
    required this.onOpenLink,
    required this.onShowActions,
    required this.messagesEnabled,
  });

  final MyFriendsController controller;
  final MyFriendsPageState state;
  final String imageReferer;
  final bool isActive;
  final PageStorageKey<String> listKey;
  final ValueChanged<ForumFriendFeedItem> onOpenLink;
  final bool messagesEnabled;
  final void Function(ForumFriendFeedItem, Offset) onShowActions;

  @override
  State<_FriendsFeed> createState() => _FriendsFeedState();
}

class _FriendsFeedState extends State<_FriendsFeed> {
  final _scrollController = FeedPaginationScrollController();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleFeedChanged);
  }

  void _handleFeedChanged() {
    // TabBarView can defer child updates until its transition finishes.
    // Retire the old feed's animation at the source notification instead.
    if (!widget.controller.isCurrentOwner ||
        widget.controller.value.query.scope != widget.state.query.scope) {
      _scrollController.cancelReturn();
    }
  }

  @override
  void didUpdateWidget(covariant _FriendsFeed oldWidget) {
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

  // Outgoing tabs can receive gestures while a swipe is still animating.
  bool _current(BuildContext context) =>
      widget.isActive &&
      widget.controller.isCurrentOwner &&
      widget.controller.value.query.scope == widget.state.query.scope &&
      widget.controller.value.currentPage == widget.state.currentPage &&
      (ModalRoute.isCurrentOf(context) ?? true);

  Future<void> _loadPage(int page) {
    if (!_current(context) || widget.state.isLoading) return Future.value();
    final controller = widget.controller;
    final scope = widget.state.query.scope;
    return _scrollController.changePage(
      load: () => controller.loadPageNumber(page),
      currentPage: () => controller.value.data?.page,
      isCurrent: () =>
          mounted &&
          identical(widget.controller, controller) &&
          widget.isActive &&
          controller.isCurrentOwner &&
          controller.value.query.scope == scope &&
          (ModalRoute.isCurrentOf(context) ?? true),
      animate: () => !AppMotion.reduceMotion(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final state = widget.state;
    final data = state.data;
    final scope = state.query.scope;
    final l10n = AppLocalizations.of(context);
    return TickerMode(
      enabled: widget.isActive,
      child: Column(
        children: [
          if (data != null &&
              scope == ForumFriendFeedScope.friends &&
              data.items.any(
                (item) => state.unverifiedRemovalUserIds.contains(item.userId),
              ))
            FriendRemovalVerification(
              key: const Key('my-friends-removal-verification'),
              isBusy: state.isLoading || state.isRemoving,
              onVerify: () {
                if (_current(context)) unawaited(controller.refresh());
              },
            ),
          Expanded(
            child: ForumPullToRefresh(
              onRefresh: () =>
                  _current(context) ? controller.refresh() : Future.value(),
              child: EInkScrollPager(
                controller: _scrollController,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _scrollController.handleScrollNotification,
                  child: NetworkContentReveal(
                    identity: widget.listKey,
                    isLoading:
                        data == null && widget.isActive && state.isLoading,
                    hasContent: data != null,
                    child: CustomScrollView(
                      key: widget.listKey,
                      controller: _scrollController,
                      physics: ForumPullToRefresh.scrollPhysics,
                      slivers: [
                        if (data == null)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: !widget.isActive
                                ? const SizedBox.shrink()
                                : state.isLoading
                                ? AppLoadingState(label: l10n.commonLoading)
                                : Center(
                                    child: FriendReadFailure(
                                      failure: state.failure,
                                      onRetry: () {
                                        if (_current(context)) {
                                          unawaited(controller.refresh());
                                        }
                                      },
                                    ),
                                  ),
                          )
                        else if (data.items.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: FriendEmptyState(scope: scope),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                            sliver: SliverList.separated(
                              itemCount: data.items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final item = data.items[index];
                                final hasIdentity = RegExp(r'^[1-9]\d*$')
                                    .hasMatch(item.userId);
                                return FriendListRow(
                                  key: Key(
                                    hasIdentity
                                        ? 'my-friends-user-${item.userId}'
                                        : 'my-friends-anonymous-$index',
                                  ),
                                  item: item,
                                  imageReferer: widget.imageReferer,
                                  onOpenLink:
                                      hasIdentity &&
                                          item.profileUrl?.isNotEmpty == true
                                      ? () {
                                          if (_current(context)) {
                                            widget.onOpenLink(item);
                                          }
                                        }
                                      : null,
                                  onShowActions:
                                      hasIdentity &&
                                          (widget.messagesEnabled ||
                                              canRemoveFriend(state, item))
                                      ? (details) {
                                          if (_current(context)) {
                                            widget.onShowActions(
                                              item,
                                              details.globalPosition,
                                            );
                                          }
                                        }
                                      : null,
                                );
                              },
                            ),
                          ),
                        if (data != null)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  if (state.failure != null)
                                    FriendReadFailure(
                                      failure: state.failure,
                                      onRetry: () {
                                        if (_current(context)) {
                                          final failedPage = state.failedPage;
                                          if (failedPage != null) {
                                            unawaited(_loadPage(failedPage));
                                          } else {
                                            unawaited(controller.refresh());
                                          }
                                        }
                                      },
                                    ),
                                  NativePaginationBar(
                                    currentPage: state.currentPage,
                                    lastPage: state.lastPage,
                                    hasMore: state.hasMore,
                                    canLoadPrevious: state.canLoadPrevious,
                                    isLoading:
                                        state.isLoading || state.isRemoving,
                                    onLoadPrevious: () {
                                      unawaited(
                                        _loadPage(state.currentPage - 1),
                                      );
                                    },
                                    onLoadNext: () {
                                      unawaited(
                                        _loadPage(state.currentPage + 1),
                                      );
                                    },
                                    onSelectPage: (page) async {
                                      await WidgetsBinding.instance.endOfFrame;
                                      if (!context.mounted ||
                                          !_current(context)) {
                                        return;
                                      }
                                      await _loadPage(page);
                                    },
                                    previousLabel: l10n.commonPreviousPage,
                                    currentLabel: l10n.commonPage(
                                      state.currentPage,
                                    ),
                                    nextLabel: state.hasMore
                                        ? l10n.commonNextPage
                                        : l10n.commonNoMore,
                                    previousButtonKey: const Key(
                                      'my-friends-page-previous',
                                    ),
                                    currentPageButtonKey: const Key(
                                      'my-friends-page-current',
                                    ),
                                    nextButtonKey: const Key(
                                      'my-friends-page-next',
                                    ),
                                    menuKeyPrefix: 'my-friends-page',
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
