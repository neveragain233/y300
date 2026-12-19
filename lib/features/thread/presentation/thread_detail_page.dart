import 'package:y300/shared/widgets/network_content_reveal.dart';

import 'dart:async';

import 'package:y300/features/thread/presentation/services/thread_image_reader_return_coordinator.dart';
import 'package:y300/shared/widgets/app_loading_indicator.dart';
import 'package:y300/features/thread/presentation/services/thread_post_actions.dart';
import 'package:y300/features/thread/presentation/services/thread_post_navigation.dart';
import 'package:y300/features/auth/application/verified_session_owner.dart';

import 'package:y300/features/thread/domain/models/thread_controls_preferences.dart';
import 'package:y300/features/thread/presentation/thread_controls_preferences_controller.dart';
import 'package:y300/features/thread/presentation/thread_controls_settings_page.dart';
import 'package:y300/features/thread/presentation/services/thread_eink_paging_bridge.dart';
import 'package:y300/features/thread/presentation/services/thread_floor_navigation_coordinator.dart';
import 'package:y300/features/thread/presentation/services/thread_reply_tail_coordinator.dart';
import 'package:y300/features/thread/presentation/services/thread_controls_visibility_controller.dart';
import 'package:y300/features/thread/presentation/widgets/thread_floating_controls.dart';
import 'package:y300/features/thread/presentation/widgets/thread_page_picker_sheet.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:y300/shared/widgets/adaptive_panel.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/shared/widgets/app_status_views.dart';
import 'package:y300/shared/widgets/app_toolbar_actions.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';
import 'package:y300/shared/widgets/transient_feedback_layout.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:y300/features/thread/domain/services/thread_post_navigation_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/app/localization/app_server_content_conversion_provider.dart';
import 'package:y300/app/theme/app_layout_tokens.dart';
import 'package:y300/app/navigation/adaptive_detail_host.dart';
import 'package:y300/core/config/app_config.dart';
import 'package:y300/core/network/yamibo_forum_transport_providers.dart';
import 'package:y300/features/cache/data/providers/image_cache_providers.dart';
import 'package:y300/features/composer_shared/domain/models/composer_kind.dart';
import 'package:y300/features/composer_shared/presentation/services/composer_text_resolver.dart';
import 'package:y300/features/content_filter/application/blocked_keywords_controller.dart';
import 'package:y300/features/content_filter/application/blocked_threads_controller.dart';
import 'package:y300/features/content_filter/application/content_filter_exemptions.dart';
import 'package:y300/features/content_filter/domain/models/blocked_keyword.dart';
import 'package:y300/features/content_filter/domain/models/blocked_thread.dart';
import 'package:y300/features/content_filter/domain/services/keyword_filter_matcher.dart';
import 'package:y300/features/content_filter/domain/services/thread_block_identity.dart';
import 'package:y300/features/blacklist/application/blacklist_sync_controller.dart';
import 'package:y300/features/blacklist/application/blacklist_display_preferences_controller.dart';
import 'package:y300/features/blacklist/presentation/blacklist_author_gate_view.dart';
import 'package:y300/features/content_filter/presentation/blocked_keywords_page.dart';
import 'package:y300/features/content_filter/presentation/services/blacklist_user_action.dart';
import 'package:y300/features/content_filter/presentation/services/thread_block_action.dart';
import 'package:y300/features/content_filter/presentation/widgets/blocked_keyword_thread_gate_view.dart';
import 'package:y300/features/content_filter/presentation/widgets/blocked_thread_gate_view.dart';
import 'package:y300/features/history/data/providers/history_providers.dart';
import 'package:y300/features/history/domain/models/history_models.dart';
import 'package:y300/features/history/domain/services/history_diagnostic_recorder.dart';
import 'package:y300/features/history/domain/services/history_visit_recorder.dart';
import 'package:y300/features/reply/domain/models/reply_models.dart';
import 'package:y300/features/reply/presentation/reply_composer_page.dart';
import 'package:y300/features/reply/presentation/reply_composer_state.dart';
import 'package:y300/features/reader_shared/domain/rich_text/text_conversion/text_conversion_mode.dart';
import 'package:y300/features/reader_shared/domain/rich_text/text_conversion/text_converter_factory.dart';
import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';
import 'package:y300/features/thread/domain/models/thread_image_open_models.dart';
import 'package:y300/features/thread/domain/models/thread_ui_feedback.dart';
import 'package:y300/features/thread/domain/models/thread_post_target.dart';
import 'package:y300/features/content_rendering_shared/content_rendering.dart';
import 'package:y300/features/thread/presentation/thread_detail_controller.dart';
import 'package:y300/features/thread/presentation/thread_post_comment_projection_provider.dart';
import 'package:y300/features/thread/presentation/thread_content_projection_providers.dart';
import 'package:y300/features/thread/presentation/thread_detail_content_projection.dart';
import 'package:y300/features/thread/presentation/thread_detail_content_projector.dart';
import 'package:y300/features/thread/presentation/mappers/thread_history_visit_mapper.dart';
import 'package:y300/features/thread/presentation/services/thread_history_commit_guard.dart';
import 'package:y300/features/thread/presentation/thread_detail_state.dart';
import 'package:y300/features/thread/presentation/thread_text_resolver.dart';
import 'package:y300/features/thread/presentation/models/thread_inline_selection_target.dart';
import 'package:y300/features/thread/presentation/widgets/thread_detail_theme.dart';
import 'package:y300/features/thread/presentation/widgets/thread_detail_app_bar.dart';
import 'package:y300/features/thread/presentation/widgets/thread_detail_more_menu.dart';
import 'package:y300/features/thread/presentation/widgets/thread_detail_widgets.dart';
import 'package:y300/features/tags/presentation/yamibo_tag_thread_page.dart';
import 'package:y300/shared/widgets/forum_pull_to_refresh.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/features/thread/domain/contracts/thread_body_reading_observer.dart';
import 'package:y300/features/thread/presentation/services/thread_body_reading_coordinator.dart';

part 'thread_detail_page_helpers.dart';

class ThreadDetailPage extends ConsumerStatefulWidget {
  const ThreadDetailPage({
    super.key,
    required this.tid,
    this.subject = '',
    this.initialPage,
    this.targetPid,
    this.initialHandoff,
    this.landing = ThreadPostLanding.top,
    this.initialForumName,
    this.bodyReadingObserver,
    this.gateBlockedEntry = false,
    this.bypassKeywordThreadGate = false,
    this.exemptFromContentFilter = false,
  }) : assert(
         landing == ThreadPostLanding.top ||
             (targetPid != null && targetPid != ''),
         'A body-end landing requires a target post.',
       );

  final String tid;
  final String subject;
  final int? initialPage;
  final String? targetPid;
  final ThreadDetailHandoff? initialHandoff;
  final ThreadPostLanding landing;
  final String? initialForumName;
  final ThreadBodyReadingObserver? bodyReadingObserver;

  /// Whether this entry must consult local blocked-thread rules before
  /// requesting the body.
  ///
  /// Direct links, favorites and history opt in; list entries already filter
  /// their rows and keep their existing first-frame behavior.
  final bool gateBlockedEntry;

  /// Whether the reader already confirmed viewing this thread from a filtered
  /// list placeholder in the current navigation flow.
  final bool bypassKeywordThreadGate;
  final bool exemptFromContentFilter;

  @override
  ConsumerState<ThreadDetailPage> createState() => _ThreadDetailPageState();
}

class _ThreadDetailPageState extends ConsumerState<ThreadDetailPage>
    with WidgetsBindingObserver {
  late final ScrollController _scrollController;
  late final ThreadImageReaderReturnCoordinator _imageReaderReturnCoordinator;
  late final ThreadFloorNavigationCoordinator _floorNavigation;
  late final ThreadEInkPagingBridge _eInkPagingBridge;
  late final ThreadReplyTailCoordinator _replyTail;
  late final ThreadDetailScrollTitleObserver _titleObserver;
  Set<String> _tailMembership = const <String>{};
  int _blacklistRevision = 0;
  bool _filteredTailExpanded = false;
  bool _allowedKeywordThreadView = false;
  String? _lastTailContextKey;
  final _controlsVisibility = ThreadControlsVisibilityController();
  double _controlsHeight = 56;
  double _rightControlsHeight = 56;
  double _repliesHeaderHeight = 0;
  int _repliesHeaderAnchorRevision = 0;
  Timer? _highlightClearTimer;
  String? _highlightPostPid;
  bool _targetHighlightStarted = false;
  String? _latestImageReferer;

  final ThreadHistoryCommitGuard _historyCommitGuard =
      ThreadHistoryCommitGuard();
  bool _didReportHistoryDuplicate = false;
  bool _postActionActive = false;
  bool _replyComposerActive = false;
  final _postRouteSession = ThreadPostNavigationSession();
  final _selectionRouteSession = ThreadPostNavigationSession();
  ThreadInlineSelectionTarget? _inlineSelectionTarget;
  bool _suppressingSelectionExitTap = false;
  ThreadBodyReadingCoordinator? _bodyReadingCoordinator;
  bool _readingResumed = true;
  bool _readingVisible = false;
  bool _readingClosing = false;
  int _readingSuspensions = 0;
  int _readingVisibilityRevision = 0;
  int _readingCloseRevision = 0;
  int _readingOwnerRevision = 0;
  int _pageReturnGeneration = 0;
  bool _allowedBlockedView = false;
  bool _allowedBlacklistedAuthorView = false;

  @override
  void initState() {
    super.initState();
    _allowedKeywordThreadView = widget.bypassKeywordThreadGate;
    _scrollController = ScrollController();
    _titleObserver = ThreadDetailScrollTitleObserver(isMounted: () => mounted);
    _imageReaderReturnCoordinator = ThreadImageReaderReturnCoordinator(
      scrollController: _scrollController,
    )..topInsetForPost = _imageReturnTopInset;

    _floorNavigation = ThreadFloorNavigationCoordinator(
      readPage: _readFloorPage,
      loadAdjacent: _loadAdjacentFloor,
      loadTopicBody: _loadTopicBody,
      onStarted: () {
        ref
            .read(threadDetailControllerProvider(_currentThreadArgs).notifier)
            .cancelFloorPageLoad();
        _controlsVisibility.reset();
        _bodyReadingCoordinator?.beginExplicitNavigation();
      },
      onConfirmed: () => _bodyReadingCoordinator?.markUserNavigation(),
      onBoundaryReached: () => unawaited(HapticFeedback.lightImpact()),
      onTailPending: _retryReplyTail,
    );
    _eInkPagingBridge = ThreadEInkPagingBridge(
      readPage: _readFloorPage,
      floorNavigation: _floorNavigation,
      bottomControlsOcclusion: () => _controlsHeight + 16,
      onNextPage: () => _runPageActionAndScrollTop(
        ref
            .read(threadDetailControllerProvider(_currentThreadArgs).notifier)
            .loadNextPage,
      ),
      onPreviousPage: () => _runPageActionAndScrollTop(
        ref
            .read(threadDetailControllerProvider(_currentThreadArgs).notifier)
            .loadPreviousPage,
      ),
      onReturnToFirstPost: () => _goToFirstPost(
        ref.read(threadDetailControllerProvider(_currentThreadArgs).notifier),
      ),
      onTailPending: _retryReplyTail,
    );
    _replyTail = ThreadReplyTailCoordinator(
      readPage: (page, queryParameters) => ref
          .read(threadDetailControllerProvider(_currentThreadArgs).notifier)
          .readReplyTailPage(page, queryParameters: queryParameters),
    )..addListener(_handleReplyTailChanged);
    _bindReadingObserver();
  }

  void _bindReadingObserver() {
    final observer = widget.bodyReadingObserver;
    if (observer == null) return;
    WidgetsBinding.instance.addObserver(this);
    _bodyReadingCoordinator = ThreadBodyReadingCoordinator(
      observer: observer,
      scrollController: _scrollController,
      initialTargetPid: widget.targetPid,
    )..setActive(false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) {
      _pageReturnGeneration++;
    }
    _syncReadingVisibility();
    // 字体、宽度与主题变化会改变首楼标题边界，下一帧重新核对。
    _titleObserver.schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _readingResumed = state == AppLifecycleState.resumed;
    _syncReadingVisibility();
  }

  void _syncReadingVisibility() {
    if (!mounted) return;
    final routeCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    if (!routeCurrent && _floorNavigation.isNavigating) {
      _cancelFloorNavigation();
    }
    final observer = widget.bodyReadingObserver;
    if (observer == null || !mounted || _readingClosing) return;
    final frontmost = routeCurrent && _readingSuspensions == 0;
    final visible = frontmost && _readingResumed;
    if (_readingVisible == visible) return;
    _readingVisible = visible;
    final revision = ++_readingVisibilityRevision;
    if (visible) {
      observer.onVisibility(frontmost: frontmost, resumed: _readingResumed);
      _bodyReadingCoordinator?.setActive(true);
      return;
    }
    _bodyReadingCoordinator?.setActive(false);
    _pauseReading(observer);
    // Stop new measurements immediately, then flush the last confirmed lease
    // before changing producer visibility and invalidating that lease.
    unawaited(() async {
      await _flushReading(observer);
      if (mounted &&
          revision == _readingVisibilityRevision &&
          identical(observer, widget.bodyReadingObserver)) {
        observer.onVisibility(frontmost: frontmost, resumed: _readingResumed);
      }
    }());
  }

  Future<void> _flushReading(ThreadBodyReadingObserver observer) async {
    try {
      await observer.flush();
    } catch (error) {
      debugPrint('[ThreadBodyReading] flush_failure=${error.runtimeType}');
    }
  }

  void _pauseReading(ThreadBodyReadingObserver observer) {
    if (observer is ThreadBodyReadingSuspension) {
      (observer as ThreadBodyReadingSuspension).suspendForFlush();
    }
    observer.cancelPendingCompletion();
  }

  Future<void> _runReadingViewAction(
    FutureOr<void> Function() action, {
    bool userNavigation = false,
    bool preserveFloorNavigation = false,
  }) async {
    _exitInlineSelection();
    final observer = widget.bodyReadingObserver;
    if (!preserveFloorNavigation) _cancelFloorNavigation();
    _controlsVisibility.reset();
    final ownerRevision = _readingOwnerRevision;
    if (observer == null) {
      await action();
      return;
    }
    _readingSuspensions++;
    if (userNavigation) _bodyReadingCoordinator?.markUserNavigation();
    _bodyReadingCoordinator?.setActive(false);
    _pauseReading(observer);
    try {
      await _flushReading(observer);
      if (mounted && ownerRevision == _readingOwnerRevision) await action();
    } finally {
      if (mounted && ownerRevision == _readingOwnerRevision) {
        _readingSuspensions--;
        _readingVisible = false;
        _syncReadingVisibility();
      }
    }
  }

  Future<void> _closeReadingAndPop() async {
    if (_readingClosing) return;
    final observer = widget.bodyReadingObserver;
    if (observer == null) return;
    final tid = widget.tid;
    final targetPid = widget.targetPid;
    final closeRevision = ++_readingCloseRevision;
    bool isCurrent() =>
        mounted &&
        closeRevision == _readingCloseRevision &&
        identical(observer, widget.bodyReadingObserver) &&
        tid == widget.tid &&
        targetPid == widget.targetPid;
    _readingClosing = true;
    _readingVisibilityRevision++;
    _bodyReadingCoordinator?.setActive(false);
    _pauseReading(observer);
    await _flushReading(observer);
    observer.retire();
    if (!isCurrent()) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isCurrent()) Navigator.of(context).pop();
    });
  }

  @override
  void didUpdateWidget(covariant ThreadDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bodyReadingObserver, widget.bodyReadingObserver) ||
        oldWidget.tid != widget.tid ||
        oldWidget.targetPid != widget.targetPid) {
      _readingCloseRevision++;
      _floorNavigation.cancel();
      _readingOwnerRevision++;
      _readingVisibilityRevision++;
      _readingClosing = false;
      _readingSuspensions = 0;
      WidgetsBinding.instance.removeObserver(this);
      _bodyReadingCoordinator?.dispose();
      _bodyReadingCoordinator = null;
      final oldObserver = oldWidget.bodyReadingObserver;
      if (oldObserver != null) {
        _pauseReading(oldObserver);
        unawaited(_flushReading(oldObserver).whenComplete(oldObserver.retire));
      }
      _readingVisible = false;
      _bindReadingObserver();
      _syncReadingVisibility();
    }
    if (oldWidget.tid != widget.tid) {
      _allowedBlacklistedAuthorView = false;
      _allowedKeywordThreadView = false;
      _filteredTailExpanded = false;
    }
    if (oldWidget.tid != widget.tid ||
        oldWidget.targetPid != widget.targetPid ||
        oldWidget.initialPage != widget.initialPage ||
        !identical(oldWidget.initialHandoff, widget.initialHandoff) ||
        oldWidget.landing != widget.landing) {
      _postRouteSession.invalidate();
      _selectionRouteSession.invalidate();
      _inlineSelectionTarget = null;
      _replyTail.reset();
      _filteredTailExpanded = false;
      _titleObserver.reset();
    }
    if (oldWidget.tid != widget.tid ||
        oldWidget.targetPid?.trim() != widget.targetPid?.trim() ||
        oldWidget.landing != widget.landing) {
      _highlightClearTimer?.cancel();
      _highlightPostPid = null;
      _targetHighlightStarted = false;
    }
  }

  @override
  void dispose() {
    _pageReturnGeneration++;
    _readingCloseRevision++;
    _readingOwnerRevision++;
    WidgetsBinding.instance.removeObserver(this);
    _bodyReadingCoordinator?.dispose();
    final observer = widget.bodyReadingObserver;
    if (observer != null && !_readingClosing) {
      _pauseReading(observer);
      unawaited(_flushReading(observer).whenComplete(observer.retire));
    }
    _postRouteSession.dispose();
    _selectionRouteSession.dispose();
    _highlightClearTimer?.cancel();
    _titleObserver.dispose();
    _replyTail
      ..removeListener(_handleReplyTailChanged)
      ..dispose();
    _floorNavigation.dispose();
    _controlsVisibility.dispose();
    _imageReaderReturnCoordinator.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!widget.exemptFromContentFilter &&
        widget.gateBlockedEntry &&
        !_allowedBlockedView) {
      final blockedRules = ref.watch(blockedThreadsControllerProvider);
      if (blockedRules.isLoading && !blockedRules.hasValue) {
        // The prompt must not flash thread content while rules load; the body
        // request starts only after this gate resolves.
        return Scaffold(
          key: const Key('thread-detail-blocked-rules-loading'),
          appBar: AppBar(),
          body: AppLoadingState(
            key: const Key('thread-detail-rules-loading'),
            label: l10n.threadDetailLoading,
          ),
        );
      }
      final rule = _blockedRuleFor(blockedRules.value);
      if (rule != null) {
        return BlockedThreadGateView(
          rule: rule,
          onViewOnce: _viewBlockedThreadOnce,
          onUnblock: () => unawaited(_unblockBlockedThread(rule)),
        );
      }
    }
    final args = ThreadDetailArgs(
      tid: widget.tid,
      subject: widget.subject,
      initialPage: widget.initialPage,
      targetPid: widget.targetPid,
      initialHandoff: widget.initialHandoff,
    );
    final asyncState = ref.watch(threadDetailControllerProvider(args));
    ref.watch(sessionRevisionProvider);
    ref.listen<AsyncValue<int>>(sessionRevisionProvider, (previous, next) {
      if (previous?.value != null && previous?.value != next.value) {
        _cancelFloorNavigation();
        _replyTail.reset();
      }
    });
    final controller = ref.read(threadDetailControllerProvider(args).notifier);
    final state =
        asyncState.value ??
        ThreadDetailPageState.initial(tid: widget.tid, subject: widget.subject);
    final isFilterExempt =
        widget.exemptFromContentFilter ||
        state.isPinned ||
        ref.watch(exemptSubForumIdsProvider).contains(state.fid.trim());
    final blacklistedUserIds = isFilterExempt
        ? const <String>{}
        : ref.watch(blacklistedUserIdsProvider);
    final hideBlacklistedThreads =
        !isFilterExempt && ref.watch(hideBlacklistedThreadsProvider);
    final topicAuthor = _topicAuthorPost(state);
    final rawSubject = state.subject.trim().isNotEmpty
        ? state.subject
        : widget.subject;
    final blacklistedTopicAuthorId = topicAuthor?.authorId.trim() ?? '';
    if (hideBlacklistedThreads &&
        blacklistedTopicAuthorId.isNotEmpty &&
        blacklistedUserIds.contains(blacklistedTopicAuthorId) &&
        !_allowedBlacklistedAuthorView) {
      return BlacklistAuthorGateView(
        subject: rawSubject,
        author: topicAuthor!.author,
        onViewOnce: () => setState(() => _allowedBlacklistedAuthorView = true),
      );
    }
    final conversionMode = ref.watch(appServerContentConversionModeProvider);
    final converter = ref.watch(textConverterProvider(conversionMode));
    final projection = _resolveProjection(
      state,
      mode: conversionMode,
      converterId: converter.id,
      candidate: ref.watch(threadDetailContentProjectionProvider(args)).value,
    );
    final keywordRules = isFilterExempt
        ? KeywordFilterRuleSet.empty
        : ref.watch(keywordFilterRulesProvider);
    if (!_allowedKeywordThreadView && keywordRules.hasBodyRules) {
      final matchedKeyword = KeywordFilterMatcher.matchThreadTopic(
        subject: rawSubject,
        convertedSubject: projection.displaySubject,
        bodyHtml: topicAuthor?.message,
        convertedBodyHtml: topicAuthor != null
            ? projection.findByPid(topicAuthor.pid)?.displayPost.message
            : null,
        ruleSet: keywordRules,
        authorId: topicAuthor?.authorId,
      );
      if (matchedKeyword != null) {
        return BlockedKeywordThreadGateView(
          subject: rawSubject,
          authorId: topicAuthor?.authorId,
          authorName: topicAuthor?.author,
          onViewOnce: () => setState(() => _allowedKeywordThreadView = true),
          onManageRules: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const BlockedKeywordsPage(),
            ),
          ),
        );
      }
    }
    final extraCommentProjection = ref
        .watch(threadPostCommentProjectionProvider(args))
        .value;
    final extraComments =
        extraCommentProjection?.matches(state.commentsByPostId) == true
        ? extraCommentProjection!.displayLists
        : const <String, List<ThreadPostCommentEntry>>{};
    final imageReferer = ref.watch(
      forumImageRefererForSourceProvider(_imageRefererFor(state)),
    );
    final htmlFirstPrecacheService = ref.watch(
      forumImagePrecacheServiceProvider,
    );
    final historyRecorder = ref.watch(historyVisitRecorderProvider);
    final historyDiagnostics = ref.watch(historyDiagnosticRecorderProvider);
    _latestImageReferer = imageReferer;
    ref.listen<AsyncValue<ThreadDetailPageState>>(
      threadDetailControllerProvider(args),
      (previous, next) {
        final previousState = previous?.value;
        final nextState = next.value;
        final previousNotice = previousState?.threadFavoriteNotice;
        final nextNotice = nextState?.threadFavoriteNotice;
        if (nextNotice != null && nextNotice != previousNotice) {
          showTransientSnackBar(
            context,
            ThreadTextResolver.actionNotice(l10n, nextNotice),
          );
        }
        final nextFailure = nextState?.loadFailure;
        if (nextState != null &&
            nextState.posts.isNotEmpty &&
            nextFailure != null &&
            !identical(nextFailure, previousState?.loadFailure)) {
          showTransientSnackBar(
            context,
            ThreadTextResolver.loadFailure(
              l10n,
              nextFailure.code,
              nextFailure.detail,
            ),
            snackBarKey: const Key('thread-detail-page-load-failed'),
          );
        }
      },
    );
    final palette = ThreadDetailNativePalette.resolve(Theme.of(context));
    final controlsPreferences =
        ref.watch(threadControlsPreferencesControllerProvider).value ??
        const ThreadControlsPreferences();
    ref.listen<AsyncValue<ThreadControlsPreferences>>(
      threadControlsPreferencesControllerProvider,
      (previous, next) {
        if (previous?.value?.hideOnScroll != next.value?.hideOnScroll) {
          _controlsVisibility.reset();
        }
      },
    );
    final tailMembership = _tailMembershipFor(
      blacklistedUserIds,
      allowedAuthorId: _allowedBlacklistedAuthorView
          ? blacklistedTopicAuthorId
          : null,
    );
    if (!_sameIds(_tailMembership, tailMembership)) {
      _tailMembership = tailMembership;
      _blacklistRevision++;
    }
    final tailContextKey =
        '${state.tid}|${_queryIdentityFor(state)}|${state.currentPage}|$_blacklistRevision|${keywordRules.revision}';
    if (_lastTailContextKey != tailContextKey) {
      _lastTailContextKey = tailContextKey;
      _filteredTailExpanded = false;
    }
    _replyTail.observe(
      threadId: state.tid.trim().isEmpty ? widget.tid : state.tid,
      queryIdentity: _queryIdentityFor(state),
      queryParameters: state.queryParameters,
      page: state.currentPage,
      posts: state.posts,
      isLastPage: _isThreadLastPage(state),
      blacklistedUserIds: _tailMembership,
      pinnedPid: widget.targetPid,
      filterIdentity: Object.hash(_blacklistRevision, keywordRules.revision),
      hasActiveFilters:
          _tailMembership.isNotEmpty || keywordRules.hasReplyRules,
      evaluatePost: (post) => _evaluateReplyFilter(
        post,
        blacklistedUserIds: _tailMembership,
        keywordRules: keywordRules,
        convertedHtml: projection.findByPid(post.pid)?.displayPost.message,
      ),
    );
    _floorNavigation.refresh();
    _scheduleHistoryVisit(
      asyncState: asyncState,
      state: state,
      recorder: historyRecorder,
      diagnostics: historyDiagnostics,
    );

    _syncTitleStructure(state);
    final activeSelection = _resolveActiveSelection(state);
    if (_inlineSelectionTarget != null && activeSelection == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _inlineSelectionTarget == null) return;
        final latest = ref.read(threadDetailControllerProvider(args)).value;
        if (latest == null || _resolveActiveSelection(latest) == null) {
          setState(() => _inlineSelectionTarget = null);
        }
      });
    }

    final page = Scaffold(
      backgroundColor: palette.background,
      appBar: ThreadDetailAppBar(
        toolbarHeight: ThreadDetailAppBar.resolveToolbarHeight(context),
        leading: widget.bodyReadingObserver == null
            ? adaptiveDetailBackButton(context)
            : AppToolbarBackButton(
                onPressed: () {
                  if (activeSelection != null) {
                    _exitInlineSelection();
                    return;
                  }
                  unawaited(_closeReadingAndPop());
                },
              ),
        forumName: projection.displayForumName,
        initialForumName: widget.initialForumName,
        subject: projection.displaySubject,
        showSubject: _titleObserver.showSubject,
        onCopyLink: () => unawaited(_copyThreadUrl(state)),
        actions: [
          IconButton(
            key: const Key('thread-detail-first-post-button'),
            tooltip: l10n.threadControlsFirstPost,
            onPressed: asyncState.value == null || state.posts.isEmpty
                ? null
                : () => unawaited(_goToFirstPost(controller)),
            icon: const Icon(Icons.vertical_align_top),
          ),
          const AdaptiveDetailExpandAction(),
        ],
      ),
      body: Column(
        children: [
          if (_topicTagsFor(state) case final tags when tags.isNotEmpty)
            ThreadTopicTagBar(tags: tags, onOpenTag: _openThreadTag),
          Expanded(
            // pager 只包实际滚动区，边缘层不会覆盖顶部分类标签栏。
            child: EInkScrollPager(
              controller: _scrollController,
              suspendInteractions: activeSelection != null,
              boundaryDelegate: _eInkPagingBridge,
              stepResolver: _eInkPagingBridge.resolveStep,
              cornerPadding: EdgeInsets.only(
                right: 12,
                bottom: 24 + _rightControlsHeight,
              ),
              edgeTapAllowed: true,
              edgeTopInset: _repliesHeaderHeight > 0
                  ? _repliesHeaderHeight
                  : 56,
              edgeBottomInset: _controlsHeight + 16,
              syncHardwarePageKeys: true,
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: _handleThreadMetricsNotification,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _handleThreadScrollNotification,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppLayoutTokens.readingMaxWidth,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) => MediaQuery(
                          data: MediaQuery.of(context)
                              .copyWith(size: constraints.biggest),
                          child: NetworkContentReveal(
                            identity: args,
                            isLoading:
                                asyncState.isLoading && state.posts.isEmpty,
                            hasContent: state.posts.isNotEmpty,
                            preferFadeIn: switch (state.readMetadata?.origin) {
                              DataReadOrigin.network ||
                              DataReadOrigin.cachedDocumentFallback ||
                              DataReadOrigin.mixed => true,
                              _ => false,
                            },
                            child: (asyncState.isLoading && state.posts.isEmpty)
                                ? ThreadDetailEntrySurface(
                                    subject: projection.displaySubject,
                                    child: AppLoadingState(
                                      key: ValueKey(args),
                                      label: l10n.threadDetailLoading,
                                    ),
                                  )
                                : (asyncState.hasError ||
                                          state.errorMessage != null) &&
                                      state.posts.isEmpty
                                ? ThreadDetailErrorView(
                                    subject: projection.displaySubject,
                                    message: state.loadFailure == null
                                        ? ThreadTextResolver.loadFailure(
                                            l10n,
                                            ThreadUiErrorCode.loadFailed,
                                            state.errorMessage,
                                          )
                                        : ThreadTextResolver.loadFailure(
                                            l10n,
                                            state.loadFailure!.code,
                                            state.loadFailure!.detail,
                                          ),
                                    onRetry: controller.refresh,
                                    onOpenHome: widget.targetPid == null
                                        ? null
                                        : () {
                                            Navigator.of(
                                              context,
                                            ).pushReplacement(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    ThreadDetailPage(
                                                      tid: widget.tid,
                                                      subject: widget.subject,
                                                    ),
                                              ),
                                            );
                                          },
                                  )
                                : ForumPullToRefresh(
                                    enabled: activeSelection == null,
                                    onRefresh: () => _runReadingViewAction(
                                      () => controller.refresh(
                                        forceNetwork: true,
                                      ),
                                    ),
                                    child: ThreadDetailContent(
                                      key: _titleObserver.viewportKey,
                                      firstPostTitleKey:
                                          _titleObserver.titleKey,
                                      repliesHeaderAnchorRevision:
                                          _repliesHeaderAnchorRevision,
                                      defaultRatingsExpanded:
                                          controlsPreferences
                                              .expandRatingsByDefault,
                                      floorNavigation: _floorNavigation,
                                      onRepliesHeaderHeightChanged: (height) {
                                        if (mounted &&
                                            (_repliesHeaderHeight - height)
                                                    .abs() >
                                                .5) {
                                          _repliesHeaderHeight = height;
                                        }
                                      },
                                      bottomInset:
                                          MediaQuery.viewInsetsOf(context)
                                                  .bottom >
                                              0
                                          ? 0
                                          : _controlsHeight +
                                                32 +
                                                MediaQuery.paddingOf(context)
                                                    .bottom,
                                      imageReaderReturnCoordinator:
                                          _imageReaderReturnCoordinator,
                                      bodyReadingCoordinator:
                                          _bodyReadingCoordinator,
                                      state: state,
                                      projection: projection,
                                      allowedBlacklistedAuthorId:
                                          _allowedBlacklistedAuthorView
                                          ? blacklistedTopicAuthorId
                                          : null,
                                      displayExtraCommentsByPostId:
                                          extraComments,
                                      replyTailPosts: _replyTail.tailPosts,
                                      movedBlacklistedPids:
                                          _replyTail.movedPids,
                                      showReplyTail: _replyTail.showTail,
                                      replyTailRevision: _replyTail.revision,
                                      filteredTailExpanded:
                                          _filteredTailExpanded,
                                      onToggleFilteredTail: () {
                                        final nextExpanded =
                                            !_filteredTailExpanded;
                                        setState(() {
                                          _filteredTailExpanded = nextExpanded;
                                        });
                                        if (nextExpanded &&
                                            _replyTail.tailPending &&
                                            !_replyTail.isCollecting &&
                                            !_replyTail.hasFailure) {
                                          _retryReplyTail();
                                        }
                                        _floorNavigation.refresh();
                                      },
                                      tailReasonsByPid: _replyTail.reasonsByPid,
                                      tailCollecting: _replyTail.isCollecting,
                                      tailHasFailure: _replyTail.hasFailure,
                                      tailHasBudgetLimitation:
                                          _replyTail.hasBudgetLimitation,
                                      onRetryTailCollect: _retryReplyTail,
                                      keywordFilterRules: keywordRules,
                                      exemptFromContentFilter: isFilterExempt,
                                      hiddenQuotePlaceholderText:
                                          l10n.threadKeywordHiddenQuote,
                                      scrollController: _scrollController,
                                      highlightPostPid: _highlightPostPid,
                                      targetPid: widget.targetPid,
                                      landing: widget.landing,
                                      onTargetVisible: _onTargetVisible,
                                      imageReferer: _imageRefererFor(state),
                                      onLoadPreviousPage: () {
                                        if (_selectionBlocksNavigationTap) {
                                          return;
                                        }
                                        unawaited(
                                          _runPageActionAndScrollTop(
                                            controller.loadPreviousPage,
                                          ),
                                        );
                                      },
                                      onLoadNextPage: () {
                                        if (_selectionBlocksNavigationTap) {
                                          return;
                                        }
                                        unawaited(
                                          _runPageActionAndScrollTop(
                                            controller.loadNextPage,
                                          ),
                                        );
                                      },
                                      onOpenPagePicker: (anchorContext) {
                                        if (_selectionBlocksNavigationTap) {
                                          return;
                                        }
                                        unawaited(
                                          _selectThreadPage(
                                            controller,
                                            state,
                                            anchorContext: anchorContext,
                                          ),
                                        );
                                      },
                                      onToggleAuthorFilter: () =>
                                          _runReadingViewAction(
                                            state.isOnlyAuthorView
                                                ? controller.openAllPosts
                                                : controller.openOnlyAuthor,
                                            userNavigation: true,
                                          ),
                                      onOrderChanged: (reverse) => unawaited(
                                        _runOrderViewAction(
                                          reverse
                                              ? controller.openReverseOrder
                                              : controller.openNormalOrder,
                                          anchorRepliesHeader: !reverse,
                                        ),
                                      ),
                                      onOpenAuthorProfile: _openAuthorProfile,
                                      onOpenCommentAuthorProfile:
                                          _openCommentAuthorProfile,
                                      onOpenRatingAuthorProfile:
                                          _openRatingAuthorProfile,
                                      onCopyActionUrl: _copyActionUrl,
                                      onOpenPostLink: _openForumLink,
                                      onOpenPostImages: _openPostImages,
                                      onOpenPostActions: (press) {
                                        final (post, position) = press;
                                        final postProjection = projection
                                            .findByPid(post.pid);
                                        _openPostActions(
                                          args,
                                          state,
                                          controller,
                                          post,
                                          postProjection?.displayPost ?? post,
                                          position: position,
                                        );
                                      },
                                      onOpenPostActionsWithTrigger: (trigger) {
                                        final postProjection = projection
                                            .findByPid(trigger.post.pid);
                                        _openPostActions(
                                          args,
                                          state,
                                          controller,
                                          trigger.post,
                                          postProjection?.displayPost ??
                                              trigger.post,
                                          position: trigger.globalPosition,
                                          trigger: trigger,
                                        );
                                      },
                                      inlineSelectionTarget: activeSelection,
                                      onExitInlineSelection:
                                          _exitInlineSelection,
                                      blocksSelectionExitTap: () =>
                                          _selectionBlocksNavigationTap,
                                      onOpenSelectedPostLink:
                                          _selectionNavigation.openSelectedLink,
                                      isSelectionCurrent: () =>
                                          mounted && widget.tid == args.tid,
                                      htmlImagePrecacheService:
                                          htmlFirstPrecacheService,
                                      onOpenPollOptionActions:
                                          (post, option, point) =>
                                              _openPostActions(
                                                args,
                                                state,
                                                controller,
                                                post,
                                                projection
                                                        .findByPid(post.pid)
                                                        ?.displayPost ??
                                                    post,
                                                position: point,
                                                pollOption: option,
                                              ),
                                      onTogglePollOption: (poll, option) {
                                        if (_selectionBlocksNavigationTap) {
                                          return;
                                        }
                                        controller.togglePollOption(
                                          poll,
                                          option,
                                        );
                                      },
                                      onSubmitPollVote: (poll) {
                                        if (_selectionBlocksNavigationTap) {
                                          return;
                                        }
                                        controller.submitPollVote(poll);
                                      },
                                      onLoadAllRatings: (post) {
                                        if (_selectionBlocksNavigationTap) {
                                          return;
                                        }
                                        controller.loadAllRatings(post);
                                      },
                                      onLoadMoreComments: (post) {
                                        if (_selectionBlocksNavigationTap) {
                                          return;
                                        }
                                        controller.loadMoreComments(post);
                                      },
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: ThreadFloatingControls(
        preferences: controlsPreferences,
        horizontalSafeInsets: EdgeInsets.only(
          left: MediaQuery.paddingOf(context).left,
          right: MediaQuery.paddingOf(context).right,
        ),
        navigation: _floorNavigation,
        visibility: _controlsVisibility,
        hasContent: state.posts.isNotEmpty,
        hidden: activeSelection != null,
        currentPage: state.currentPage,
        totalPages: state.lastPage,
        onJumpPage: state.posts.isNotEmpty && !state.isLoadingMore
            ? () => _selectThreadPage(controller, state)
            : null,
        onJumpPageFromContext: state.posts.isNotEmpty && !state.isLoadingMore
            ? (anchorContext) => _selectThreadPage(
                controller,
                state,
                anchorContext: anchorContext,
              )
            : null,
        onHeightChanged: (height) {
          if (mounted && (_controlsHeight - height).abs() > .5) {
            setState(() => _controlsHeight = height);
          }
        },
        onRightStackHeightChanged: (height) {
          if (mounted && (_rightControlsHeight - height).abs() > .5) {
            setState(() => _rightControlsHeight = height);
          }
        },
        favorite: state.supports(ThreadDetailCapability.favoriteEntry)
            ? IconButton(
                key: const Key('thread-detail-favorite-button'),
                tooltip: state.isThreadFavorited
                    ? l10n.threadDetailUnfavorite
                    : l10n.threadDetailFavorite,
                onPressed:
                    asyncState.value == null ||
                        state.isThreadFavoriteActionLoading ||
                        state.isThreadFavorited
                    ? null
                    : controller.favoriteThread,
                icon: state.isThreadFavoriteActionLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: AppProgressSpinner(strokeWidth: 2),
                      )
                    : Icon(
                        state.isThreadFavorited
                            ? Icons.star
                            : Icons.star_border_outlined,
                      ),
              )
            : null,
        reply:
            state.supports(ThreadDetailCapability.replyAction) &&
                asyncState.value != null
            ? () => _openThreadReplyComposer(args, state)
            : null,
        jumpPage: Builder(
          builder: (buttonContext) => IconButton(
            key: const Key('thread-detail-jump-page-button'),
            tooltip: l10n.threadControlsJumpPage,
            onPressed: state.posts.isNotEmpty && !state.isLoadingMore
                ? () => _selectThreadPage(
                    controller,
                    state,
                    anchorContext: buttonContext,
                  )
                : null,
            icon: const Icon(Icons.numbers),
          ),
        ),
        more: ThreadDetailMoreMenu(
          state: state,
          onOnlyAuthor: () => _runReadingViewAction(
            controller.openOnlyAuthor,
            userNavigation: true,
          ),
          onAllPosts: () => _runReadingViewAction(
            controller.openAllPosts,
            userNavigation: true,
          ),
          onReverseOrder: () => unawaited(
            _runOrderViewAction(
              controller.openReverseOrder,
              anchorRepliesHeader: false,
            ),
          ),
          onNormalOrder: () => unawaited(
            _runOrderViewAction(
              controller.openNormalOrder,
              anchorRepliesHeader: true,
            ),
          ),
          onReturnHome: () => unawaited(_returnHome()),
          onDisplaySettings: _openDisplaySettings,
          onControlsSettings: _openControlsSettings,
          onBlockThread: () => unawaited(_blockCurrentThread(state)),
          onBlockAuthor:
              topicAuthor != null &&
                  blacklistUserActionAvailable(
                    ref,
                    userId: topicAuthor.authorId,
                    username: topicAuthor.author,
                  )
              ? () => unawaited(
                  blockBlacklistUser(
                    context,
                    ref,
                    userId: topicAuthor.authorId,
                    username: topicAuthor.author,
                  ),
                )
              : null,
        ),
        onFirstPost: () => unawaited(_goToFirstPost(controller)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
    );
    final feedbackPage = ValueListenableBuilder<bool>(
      valueListenable: _controlsVisibility,
      builder: (context, visible, _) => TransientFeedbackObstacle(
        bottom:
            activeSelection != null ||
                (controlsPreferences.hideOnScroll && !visible)
            ? 0
            : _controlsHeight + 32 + MediaQuery.paddingOf(context).bottom,
        child: page,
      ),
    );
    // 保持返回拦截层常驻，切换选区时沿用原滚动位置。
    return PopScope<void>(
      canPop:
          activeSelection == null &&
          (widget.bodyReadingObserver == null || _readingClosing),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (activeSelection != null) {
          _exitInlineSelection();
          return;
        }
        if (widget.bodyReadingObserver != null) {
          unawaited(_closeReadingAndPop());
        }
      },
      child: feedbackPage,
    );
  }

  bool _handleThreadScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) {
      return false;
    }
    _bodyReadingCoordinator?.handleScroll(notification);
    _controlsVisibility.handle(
      notification,
      enabled:
          ref
              .read(threadControlsPreferencesControllerProvider)
              .value
              ?.hideOnScroll ??
          false,
    );
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _floorNavigation.userScrolled();
      ref
          .read(threadDetailControllerProvider(_currentThreadArgs).notifier)
          .cancelFloorPageLoad();
    }
    if (notification is ScrollEndNotification) _floorNavigation.refresh();
    if (notification case UserScrollNotification(:final direction)) {
      if (direction != ScrollDirection.idle) {
        _pageReturnGeneration++;
        _floorNavigation.userScrolled();
      }
    }
    _titleObserver.schedule();
    return false;
  }

  bool _handleThreadMetricsNotification(
    ScrollMetricsNotification notification,
  ) {
    if (notification.depth == 0) {
      _bodyReadingCoordinator?.schedule();
      _floorNavigation.refresh();
      _titleObserver.schedule();
    }
    return false;
  }

  /// 声明首楼标题是否可能出现在正文序列顶部。
  ///
  /// 翻页、倒序与只看该作者时首楼不在当前位置，顶栏直接显示“帖子标题＋板块名”；
  /// 首屏加载中保留板块名，等正文可测后再按实际几何切换。
  void _syncTitleStructure(ThreadDetailPageState state) {
    final reverseOrFiltered =
        state.isReverseOrderView || state.isOnlyAuthorView;
    final loadsFirstPage = state.currentPage == 1;
    _titleObserver.updateStructure(
      tracks: !reverseOrFiltered && loadsFirstPage && state.posts.isNotEmpty,
      forceSubject: reverseOrFiltered || state.currentPage > 1,
    );
  }

  void _scheduleHistoryVisit({
    required AsyncValue<ThreadDetailPageState> asyncState,
    required ThreadDetailPageState state,
    required HistoryVisitRecorder recorder,
    required HistoryDiagnosticRecorder diagnostics,
  }) {
    if (!asyncState.hasValue ||
        state.isLoadingInitial ||
        state.errorMessage != null ||
        state.posts.isEmpty) {
      return;
    }
    final routeTid = widget.tid.trim();
    final visibleTid = state.tid.trim().isEmpty ? routeTid : state.tid.trim();
    final routeSubject = widget.subject;
    final routeForumName = widget.initialForumName;
    final routePage = widget.initialPage;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || widget.tid.trim() != routeTid) {
        return;
      }
      if (!_historyCommitGuard.tryCommit(visibleTid)) {
        if (!_didReportHistoryDuplicate) {
          _didReportHistoryDuplicate = true;
          diagnostics.recordSkip(
            surface: HistoryVisitSurface.threadNative,
            reason: 'route_session_duplicate',
          );
        }
        return;
      }
      try {
        final draft = const ThreadHistoryVisitMapper().map(
          state: state,
          routeTid: routeTid,
          routeSubject: routeSubject,
          routeForumName: routeForumName,
          routePage: routePage,
        );
        await recorder.record(draft);
      } catch (error) {
        debugPrint(
          '[ThreadDetail][native][history_record_failure] '
          'error=${error.runtimeType}',
        );
      }
    });
  }

  String _imageRefererFor(ThreadDetailPageState state) {
    final desktopUrl = state.desktopUrl?.trim();
    if (desktopUrl != null && desktopUrl.isNotEmpty) {
      return desktopUrl;
    }
    final currentPage = state.currentPage <= 0 ? 1 : state.currentPage;
    final url = Uri.parse(AppConfig.siteBaseUrl)
        .replace(
          path: '/forum.php',
          queryParameters: <String, String>{
            'mod': 'viewthread',
            'tid': widget.tid,
            'page': currentPage.toString(),
            'mobile': '2',
          },
        )
        .toString();
    return url;
  }

  void _viewBlockedThreadOnce() {
    setState(() => _allowedBlockedView = true);
  }

  Future<void> _unblockBlockedThread(BlockedThread rule) async {
    final l10n = AppLocalizations.of(context);
    final restored = await ref
        .read(blockedThreadsControllerProvider.notifier)
        .unblock(rule.tid);
    if (!mounted) {
      return;
    }
    if (!restored) {
      showTransientSnackBar(context, l10n.contentFilterSaveFailed);
      return;
    }
    setState(() => _allowedBlockedView = true);
  }

  Future<void> _blockCurrentThread(ThreadDetailPageState state) async {
    final subject = state.subject.trim().isNotEmpty
        ? state.subject
        : widget.subject;
    final blocked = await ThreadBlockAction.block(
      context,
      ref,
      tid: widget.tid,
      subject: subject,
    );
    if (!mounted || !blocked) {
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _cancelFloorNavigation() {
    _floorNavigation.cancel();
    if (mounted) {
      ref
          .read(threadDetailControllerProvider(_currentThreadArgs).notifier)
          .cancelFloorPageLoad();
    }
  }

  ThreadDetailArgs get _currentThreadArgs => ThreadDetailArgs(
    tid: widget.tid,
    subject: widget.subject,
    initialPage: widget.initialPage,
    targetPid: widget.targetPid,
    initialHandoff: widget.initialHandoff,
  );

  ThreadFloorPage? _readFloorPage() {
    if (!mounted) return null;
    final value = ref
        .read(threadDetailControllerProvider(_currentThreadArgs))
        .value;
    if (value == null) return null;
    final display = _displayPostsFor(value);
    return ThreadFloorPage(
      owner: (
        value.tid,
        _queryIdentityFor(value),
        ref.read(sessionRevisionProvider).value ?? 0,
        _blacklistRevision,
      ),
      page: value.currentPage,
      pids: display.map((post) => post.pid).toList(growable: false),
      hasPrevious: value.currentPage > 1,
      hasNext: value.hasMore,
      loading: value.isLoadingMore,
      topicPid: _topicPidOf(display),
      tailPending: _replyTail.isCollecting,
    );
  }

  /// 与渲染条目共用同一份展示顺序的方法定义在 [thread_detail_page_helpers.dart] 中。
  static bool _isThreadLastPage(ThreadDetailPageState s) =>
      s.currentPage > 0 &&
      !s.isLoadingInitial &&
      s.loadFailure == null &&
      s.posts.isNotEmpty &&
      !s.hasMore;

  static bool _sameIds(Set<String> left, Set<String> right) =>
      left.length == right.length && left.every(right.contains);

  /// 显式重试：末页末端操作或展开折叠栏时按需补取前序未访问页。
  void _retryReplyTail() {
    if (!mounted || !_replyTail.tailPending || _replyTail.isCollecting) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_replyTail.tailPending || _replyTail.isCollecting) {
        return;
      }
      unawaited(
        _replyTail.ensureComplete(isCurrent: () => mounted, force: true),
      );
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _handleReplyTailChanged() {
    if (!mounted) return;
    setState(() {});
  }

  /// 返回图片阅读器时，若该楼位于回复栏下方，图片顶边让出吸顶栏高度。
  double _imageReturnTopInset(String pid) {
    if (_repliesHeaderHeight <= 0) return 0;
    final posts = ref
        .read(threadDetailControllerProvider(_currentThreadArgs))
        .value
        ?.posts;
    if (posts == null || posts.isEmpty) return 0;
    final firstIndex = posts.indexWhere((post) => post.isFirst);
    if (firstIndex < 0) return _repliesHeaderHeight;
    final index = posts.indexWhere((post) => post.pid == pid);
    if (index >= 0) return index > firstIndex ? _repliesHeaderHeight : 0;
    return _replyTail.tailPosts.any((post) => post.pid == pid)
        ? _repliesHeaderHeight
        : 0;
  }

  Future<void> _goToFirstPost(ThreadDetailController controller) async {
    // 顶栏、单键与双键向下共用“返回第一页主题正文”；过滤排除首楼时先解除
    // 作者过滤，跨页加载失败保留原页和原位置。
    _floorNavigation.resetDirection();
    final current = ref
        .read(threadDetailControllerProvider(_currentThreadArgs))
        .value;
    if (current != null && current.isOnlyAuthorView) {
      await _runReadingViewAction(
        controller.openAllPosts,
        userNavigation: true,
      );
      if (!mounted) return;
    }
    await _floorNavigation.firstPost(
      animate: !MediaQuery.disableAnimationsOf(context),
    );
  }

  Future<bool> _loadTopicBody(bool Function() current) async {
    var loaded = false;
    await _runReadingViewAction(
      () async {
        if (!current() || !mounted) return;
        final provider = threadDetailControllerProvider(_currentThreadArgs);
        final controller = ref.read(provider.notifier);
        // “只看该作者”排除主题正文时先解除作者过滤，正倒序偏好保留。
        if (ref.read(provider).value?.isOnlyAuthorView == true) {
          await controller.openAllPosts();
          if (!mounted || !current()) return;
        }
        loaded = await controller.loadTopicBody(isCurrent: current);
      },
      userNavigation: true,
      preserveFloorNavigation: true,
    );
    return loaded;
  }

  Future<bool> _loadAdjacentFloor(bool forward, bool Function() current) async {
    var loaded = false;
    await _runReadingViewAction(
      () async {
        if (!current() || !mounted) return;
        loaded = await ref
            .read(threadDetailControllerProvider(_currentThreadArgs).notifier)
            .loadAdjacentForFloor(forward: forward, isCurrent: current);
      },
      userNavigation: true,
      preserveFloorNavigation: true,
    );
    return loaded;
  }

  Future<void> _selectThreadPage(
    ThreadDetailController controller,
    ThreadDetailPageState state, {
    BuildContext? anchorContext,
  }) async {
    _exitInlineSelection();
    _cancelFloorNavigation();
    _controlsVisibility.reset();
    final owner = _readFloorPage()?.owner;
    final selected = await showThreadPagePicker(
      context,
      currentPage: state.currentPage,
      lastPage: state.lastPage,
      hasMore: state.hasMore,
      anchorContext: anchorContext,
    );
    if (!mounted ||
        selected == null ||
        selected == state.currentPage ||
        _readFloorPage()?.owner != owner) {
      return;
    }
    await _runPageActionAndScrollTop(() => controller.loadPage(selected));
  }

  void _openControlsSettings() {
    _exitInlineSelection();
    _cancelFloorNavigation();
    _controlsVisibility.reset();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ThreadControlsSettingsPage(),
      ),
    );
  }

  Future<void> _runPageActionAndScrollTop(
    FutureOr<void> Function() action,
  ) async {
    _exitInlineSelection();
    final provider = threadDetailControllerProvider(_currentThreadArgs);
    final beforeState = ref.read(provider).value;
    final beforePage = beforeState?.currentPage;
    final beforeQuery = beforeState == null
        ? null
        : _queryIdentityFor(beforeState);
    final observer = widget.bodyReadingObserver;
    final ownerRevision = _readingOwnerRevision;
    final returnGeneration = ++_pageReturnGeneration;
    _cancelFloorNavigation();
    _controlsVisibility.reset();
    if (observer != null) {
      _readingSuspensions++;
      _bodyReadingCoordinator?.markUserNavigation();
      _bodyReadingCoordinator?.setActive(false);
      _pauseReading(observer);
      await _flushReading(observer);
    }
    try {
      if (!mounted || ownerRevision != _readingOwnerRevision) return;
      await action();
      if (!mounted ||
          ownerRevision != _readingOwnerRevision ||
          returnGeneration != _pageReturnGeneration ||
          ModalRoute.isCurrentOf(context) == false) {
        return;
      }
      final afterState = ref.read(provider).value;
      if (afterState == null ||
          afterState.loadFailure != null ||
          afterState.errorMessage != null ||
          (afterState.currentPage == beforePage &&
              _queryIdentityFor(afterState) == beforeQuery)) {
        return;
      }
      if (_scrollController.hasClients) {
        final pos = _scrollController.position;
        if ((pos.pixels - pos.minScrollExtent).abs() >= 1) {
          _scrollController.jumpTo(pos.minScrollExtent);
        }
      }
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted ||
          ownerRevision != _readingOwnerRevision ||
          returnGeneration != _pageReturnGeneration ||
          ModalRoute.isCurrentOf(context) == false ||
          !_scrollController.hasClients) {
        return;
      }
      final position = _scrollController.position;
      if ((position.pixels - position.minScrollExtent).abs() >= 1) {
        _scrollController.jumpTo(position.minScrollExtent);
      }
    } finally {
      if (observer != null && ownerRevision == _readingOwnerRevision) {
        _readingSuspensions--;
        if (mounted) {
          _readingVisible = false;
          _syncReadingVisibility();
        }
      }
    }
  }

  /// 切换正序／倒序后显式重置落点：倒序直跳页首，正序若含首楼则锚定至回复栏。
  Future<void> _runOrderViewAction(
    Future<void> Function() action, {
    required bool anchorRepliesHeader,
  }) async {
    _exitInlineSelection();
    final provider = threadDetailControllerProvider(_currentThreadArgs);
    final beforeState = ref.read(provider).value;
    final beforeQuery = beforeState == null
        ? null
        : _queryIdentityFor(beforeState);
    final observer = widget.bodyReadingObserver;
    final ownerRevision = _readingOwnerRevision;
    _cancelFloorNavigation();
    _controlsVisibility.reset();
    if (observer != null) {
      _readingSuspensions++;
      _bodyReadingCoordinator?.markUserNavigation();
      _bodyReadingCoordinator?.setActive(false);
      _pauseReading(observer);
      await _flushReading(observer);
    }
    try {
      if (!mounted || ownerRevision != _readingOwnerRevision) return;
      await action();
      if (!mounted || ownerRevision != _readingOwnerRevision) return;
      final afterState = ref.read(provider).value;
      if (afterState == null ||
          afterState.loadFailure != null ||
          _queryIdentityFor(afterState) == beforeQuery) {
        return;
      }
      final shouldAnchorReplies =
          anchorRepliesHeader &&
          !afterState.isReverseOrderView &&
          afterState.posts.any((post) => post.isFirst);
      if (shouldAnchorReplies) {
        setState(() => _repliesHeaderAnchorRevision++);
      }
      if (_scrollController.hasClients) {
        final position = _scrollController.position;
        final preTarget = shouldAnchorReplies ? 0.0 : position.minScrollExtent;
        final clamped = preTarget
            .clamp(position.minScrollExtent, position.maxScrollExtent)
            .toDouble();
        if ((position.pixels - clamped).abs() >= 1) {
          _scrollController.jumpTo(clamped);
        }
      }
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted ||
          ownerRevision != _readingOwnerRevision ||
          !_scrollController.hasClients) {
        return;
      }
      final position = _scrollController.position;
      final targetOffset = shouldAnchorReplies ? 0.0 : position.minScrollExtent;
      final clamped = targetOffset
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();
      if ((position.pixels - clamped).abs() >= 1) {
        _scrollController.jumpTo(clamped);
      }
    } finally {
      if (observer != null && ownerRevision == _readingOwnerRevision) {
        _readingSuspensions--;
        if (mounted) {
          _readingVisible = false;
          _syncReadingVisibility();
        }
      }
    }
  }

  Future<void> _returnHome() async {
    _exitInlineSelection();
    _cancelFloorNavigation();
    _controlsVisibility.reset();
    final observer = widget.bodyReadingObserver;
    if (observer != null && !_readingClosing) {
      _readingClosing = true;
      _readingVisibilityRevision++;
      _bodyReadingCoordinator?.setActive(false);
      _pauseReading(observer);
      await _flushReading(observer);
      observer.retire();
    }
    if (!mounted) return;
    await returnToAdaptiveRoot(context);
  }

  Future<void> _openThreadReplyComposer(
    ThreadDetailArgs args,
    ThreadDetailPageState state,
  ) async {
    if (_replyComposerActive || ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    _exitInlineSelection();
    final fid = state.fid.trim();
    final tid = state.tid.trim();
    if (fid.isEmpty || tid.isEmpty) {
      return;
    }
    _replyComposerActive = true;
    try {
      final result = await Navigator.of(context).push<ReplyComposerResult>(
        MaterialPageRoute<ReplyComposerResult>(
          builder: (_) => ReplyComposerPage(
            args: ReplyComposerArgs(
              target: ReplyTarget.thread(
                fid: fid,
                tid: tid,
                sourceUri: Uri.tryParse(_threadUrlForCopy(state)),
              ),
              title: state.subject,
            ),
          ),
        ),
      );
      await _handleReplyComposerResult(args, result);
    } finally {
      _replyComposerActive = false;
    }
  }

  Future<void> _handleReplyComposerResult(
    ThreadDetailArgs args,
    ReplyComposerResult? result,
  ) async {
    if (!mounted || result == null || !result.sent) {
      return;
    }
    _showActionNotice(
      ThreadActionNotice(
        code: ThreadActionNoticeCode.success,
        action: ThreadActionKind.reply,
        detail: ComposerTextResolver.submitSuccess(
          AppLocalizations.of(context),
          ComposerKind.reply,
          result.rawSuccessDetail,
        ),
      ),
    );
    await ref
        .read(threadDetailControllerProvider(args).notifier)
        .refreshAfterMutation();
  }

  Future<void> _copyActionUrl(String label, String url) {
    return _copyUrl(label, url);
  }

  Future<void> _copyThreadUrl(ThreadDetailPageState state) {
    return _copyUrl(
      AppLocalizations.of(context).threadDetailPostLink,
      _threadUrlForCopy(state),
    );
  }

  void _openDisplaySettings() {
    _exitInlineSelection();
    unawaited(
      // 显示设置统一走自适应面板：详情区窄屏为底部抽屉，宽屏为侧面板，
      // 不再依赖 Material 底部抽屉的拖拽手柄形态。
      showAdaptivePanel<void>(
        context: context,
        builder: (context) => const ForumHtmlReaderSettingsSheet(
          key: Key('thread-detail-display-settings-sheet'),
          showAuthorStyleControls: false,
          showResetButton: false,
        ),
      ),
    );
  }

  String _threadUrlForCopy(ThreadDetailPageState state) {
    final desktopUrl = state.desktopUrl?.trim();
    if (desktopUrl != null && desktopUrl.isNotEmpty) return desktopUrl;
    final tid = state.tid.trim().isNotEmpty
        ? state.tid.trim()
        : widget.tid.trim();
    if (tid.isEmpty) return '';
    final page = state.currentPage > 0
        ? state.currentPage
        : (widget.initialPage ?? 1);
    return Uri.parse(AppConfig.siteBaseUrl)
        .replace(
          path: '/forum.php',
          queryParameters: <String, String>{
            'mod': 'viewthread',
            'tid': tid,
            'mobile': '2',
            if (page > 1) 'page': page.toString(),
          },
        )
        .toString();
  }

  ThreadPostNavigation get _postNavigation => ThreadPostNavigation(
    routeSession: _postRouteSession,
    context: context,
    ref: ref,
    tid: widget.tid,
    imageReferer: _latestImageReferer,
    isCurrent: () => mounted,
    threadArgs: _currentThreadArgs,
  );

  ThreadPostNavigation get _selectionNavigation => ThreadPostNavigation(
    routeSession: _selectionRouteSession,
    context: context,
    ref: ref,
    tid: widget.tid,
    imageReferer: _latestImageReferer,
    isCurrent: () => mounted,
    threadArgs: _currentThreadArgs,
  );

  void _enterInlineSelection(ThreadPostActionTrigger trigger) {
    if (!mounted) return;
    setState(() {
      _inlineSelectionTarget = ThreadInlineSelectionTarget(
        pid: trigger.post.pid,
        zone: trigger.zone,
        chunkOrdinal: trigger.chunkOrdinal,
        initialSelectionPosition: trigger.globalPosition,
        session: Object(),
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

  ThreadInlineSelectionTarget? _resolveActiveSelection(
    ThreadDetailPageState state,
  ) {
    final target = _inlineSelectionTarget;
    final posts = _displayPostsFor(state);
    if (target == null || posts.isEmpty) return null;
    ThreadPost? post;
    for (final candidate in posts) {
      if (candidate.pid == target.pid) {
        post = candidate;
        break;
      }
    }
    if (post == null) return null;
    switch (target.zone) {
      case ThreadPostSelectionZone.title:
        return post.isFirst ? target : null;
      case ThreadPostSelectionZone.body:
        return target;
      case ThreadPostSelectionZone.comments:
        final commentState = state.commentsByPostId[post.pid];
        final hasComments =
            post.comments.isNotEmpty ||
            (commentState?.comments.isNotEmpty ?? false) ||
            (commentState?.nextPage ??
                    (commentState == null ? post.commentNextPage : null)) !=
                null ||
            commentState?.hasFailure == true;
        return hasComments ? target : null;
      case ThreadPostSelectionZone.ratings:
        return post.ratingSummary != null ? target : null;
    }
  }

  void _openPostImages(ThreadPost post, ThreadImageOpenRequest request) {
    if (_selectionBlocksNavigationTap) return;
    _postNavigation.openImages(
      post,
      request,
      onBeforeExit: _imageReaderReturnCoordinator.beforeExitFor(request),
    );
  }

  Future<void> _openPostActions(
    ThreadDetailArgs args,
    ThreadDetailPageState state,
    ThreadDetailController controller,
    ThreadPost sourcePost,
    ThreadPost displayPost, {
    Offset? position,
    ThreadPollOption? pollOption,
    ThreadPostActionTrigger? trigger,
  }) async {
    if (_postActionActive) return;
    _exitInlineSelection();
    _postActionActive = true;
    final resolvedTrigger =
        trigger ?? ThreadPostActionTrigger(post: sourcePost);
    final invalidation = ref.read(nativePageCacheInvalidationServiceProvider);
    try {
      final mutation =
          await ThreadPostActions(
            context: context,
            ref: ref,
            target: ThreadPostActionContext(
              tid: args.tid,
              fid: state.fid,
              subject: state.subject,
              page: state.currentPage,
              capabilities: state.capabilities,
              sourceUri: Uri.tryParse(_threadUrlForCopy(state)),
            ),
            imageReferer: _imageRefererFor(state),
            isCurrent: () => mounted && widget.tid == args.tid,
            onViewOnlyAuthor: (authorId) => _runReadingViewAction(
              () => controller.openOnlyAuthor(authorId: authorId),
              userNavigation: true,
            ),
            onBlockUser:
                blacklistUserActionAvailable(
                  ref,
                  userId: sourcePost.authorId,
                  username: sourcePost.author,
                )
                ? (post) => blockBlacklistUser(
                    context,
                    ref,
                    userId: post.authorId,
                    username: post.author,
                  )
                : null,
          ).show(
            position: position ?? resolvedTrigger.globalPosition,
            bottomInset: _controlsHeight + 16,
            sourcePost: sourcePost,
            displayPost: displayPost,
            pollOption: pollOption,
            onSelectText: () => _enterInlineSelection(resolvedTrigger),
          );
      if (mutation == null) return;
      _exitInlineSelection();
      try {
        await invalidation.invalidateThread(args.tid);
      } catch (_) {
        // A confirmed write remains valid if cache maintenance fails.
      }
      if (mounted && widget.tid == args.tid) await controller.refresh();
    } finally {
      _postActionActive = false;
    }
  }

  ThreadPost? _topicAuthorPost(ThreadDetailPageState state) {
    for (final post in state.posts) {
      if (post.isFirst) {
        return post;
      }
    }
    return null;
  }

  List<ThreadPostTagLink> _topicTagsFor(ThreadDetailPageState state) {
    if (!state.supports(ThreadDetailCapability.tagLinks)) {
      return const <ThreadPostTagLink>[];
    }
    for (final post in state.posts) {
      if (post.isFirst) {
        return post.tagLinks;
      }
    }
    return const <ThreadPostTagLink>[];
  }

  void _openThreadTag(String tagId) {
    final normalized = tagId.trim();
    if (normalized.isEmpty) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => YamiboTagThreadPage(tagId: normalized),
      ),
    );
  }

  void _openAuthorProfile(ThreadPost post) {
    if (_selectionBlocksNavigationTap) return;
    _postNavigation.openAuthor(post);
  }

  void _openCommentAuthorProfile(ThreadPostCommentEntry comment) {
    if (_selectionBlocksNavigationTap) return;
    _postNavigation.openCommentAuthor(comment);
  }

  void _openRatingAuthorProfile(ThreadPostRating rating) {
    if (_selectionBlocksNavigationTap) return;
    _postNavigation.openRatingAuthor(rating);
  }

  void _onTargetVisible(String pid) {
    if (!mounted ||
        _targetHighlightStarted ||
        widget.targetPid?.trim() != pid) {
      return;
    }
    _targetHighlightStarted = true;
    setState(() => _highlightPostPid = pid);
    _highlightClearTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted && _highlightPostPid == pid) {
        setState(() => _highlightPostPid = null);
      }
    });
  }

  void _openForumLink(String url) {
    if (_selectionBlocksNavigationTap) return;
    final args = _currentThreadArgs;
    final state = ref.read(threadDetailControllerProvider(args)).value;
    if (state != null &&
        state.supports(ThreadDetailCapability.replyAction) &&
        ThreadPostNavigation.isCurrentThreadReplyLink(
          url,
          currentTid: state.tid,
          currentFid: state.fid,
        )) {
      unawaited(_openThreadReplyComposer(args, state));
      return;
    }
    _postNavigation.openLink(url);
  }

  Future<void> _copyUrl(String label, String url) =>
      _postNavigation.copyUrl(label, url);

  void _showActionNotice(ThreadActionNotice notice) {
    _showSnackBar(
      ThreadTextResolver.actionNotice(AppLocalizations.of(context), notice),
    );
  }

  void _showSnackBar(String message) {
    showTransientSnackBar(context, message);
  }

  ThreadDetailContentProjection _resolveProjection(
    ThreadDetailPageState source, {
    required TextConversionMode mode,
    required String converterId,
    required ThreadDetailContentProjection? candidate,
  }) {
    final sourceRevision = ThreadDetailContentProjector.sourceRevisionFor(
      source,
    );
    if (candidate != null &&
        candidate.mode == mode &&
        candidate.converterId == converterId &&
        candidate.sourceRevision == sourceRevision) {
      return candidate.rebaseTransientState(source);
    }
    return ThreadDetailContentProjection.raw(
      source,
      mode: mode,
      converterId: converterId,
      sourceRevision: sourceRevision,
    );
  }
}
