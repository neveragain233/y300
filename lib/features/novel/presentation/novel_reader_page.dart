import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:y300/core/network/forum_availability.dart';
import 'package:y300/features/reader_shared/application/active_reader_session.dart';
import 'package:y300/features/reader_shared/presentation/active_reader_host.dart';
import 'package:y300/shared/widgets/adaptive_panel.dart';
import 'package:y300/features/library_shared/domain/services/chapter_search_index.dart';
import 'package:y300/features/library_shared/presentation/widgets/library_chapter_browser.dart';

import 'package:y300/features/fonts/fonts.dart';
import 'package:flutter/scheduler.dart';
import 'package:y300/features/thread/domain/models/thread_post_target.dart';
import 'package:y300/features/thread/domain/services/thread_post_navigation_session.dart';
import 'package:y300/features/thread/data/providers/thread_repository_providers.dart';
import 'package:y300/features/thread/presentation/services/thread_post_route_launcher.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/clipboard/clipboard_providers.dart';
import 'package:y300/core/config/app_config.dart';
import 'package:y300/core/eink/eink_hardware_page_keys.dart';
import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/core/eink/eink_paging_router.dart';
import 'package:y300/core/eink/eink_page_ripple.dart';
import 'package:y300/core/network/yamibo_forum_transport_providers.dart';
import 'package:y300/features/forum/domain/services/yamibo_forum_link_resolver.dart';
import 'package:y300/features/forum/presentation/webview/forum_webview_external_launcher.dart';
import 'package:y300/features/library_shared/presentation/reader/reader.dart';

import 'package:y300/features/library_shared/domain/models/reader_corner_dock_side.dart';
import 'package:y300/features/library_shared/presentation/reader/reader_corner_dock.dart';
import 'package:y300/features/library_shared/presentation/reader/reader_corner_dock_location.dart';
import 'package:y300/features/novel/application/novel_reader_display_preferences_coordinator.dart';
import 'package:y300/features/novel/application/novel_reader_vertical_session_coordinator.dart';
import 'package:y300/features/novel/presentation/services/novel_reader_vertical_tap_turn_coordinator.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/hardware_page_keys_provider.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/reader_fullscreen_provider.dart';
import 'package:y300/features/novel/domain/models/novel_reader_document.dart';
import 'package:y300/features/novel/domain/models/novel_episode_open_policy.dart';
import 'package:y300/features/novel/domain/models/novel_source_reading_context.dart';
import 'package:y300/features/novel/data/services/novel_reader_progress_diagnostics.dart';
import 'package:y300/features/novel/domain/services/novel_reader_progress_policy.dart';
import 'package:y300/features/novel/data/models/novel_models.dart';
import 'package:y300/features/novel/data/providers/novel_providers.dart';
import 'package:y300/features/novel/presentation/controllers/novel_reader_controller.dart';
import 'package:y300/features/novel/presentation/controllers/novel_chapter_interactions_dock_controller.dart';
import 'package:y300/features/novel/presentation/novel_text_resolver.dart';
import 'package:y300/features/novel/presentation/models/novel_reader_chapter_turn.dart';
import 'package:y300/features/novel/presentation/models/novel_reader_pagination_position.dart';
import 'package:y300/features/novel/presentation/models/novel_reader_conversion_position.dart';
import 'package:y300/features/novel/presentation/services/novel_reader_display_resolvers.dart';
import 'package:y300/features/novel/presentation/services/novel_reader_vertical_page_metrics.dart';
import 'package:y300/features/novel/presentation/services/novel_source_thread_route_launcher.dart';

import 'package:y300/features/novel/domain/models/novel_reading_body_geometry.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reading_body_sliver.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reader_catalog_row.dart';

import 'package:y300/features/novel/presentation/services/novel_reader_prepared_chapter_cache.dart';
import 'package:y300/features/novel/presentation/services/novel_reader_pagination_session_cache.dart';
import 'package:y300/features/novel/presentation/services/novel_reader_scroll_controller.dart';
import 'package:y300/features/novel/presentation/services/novel_forum_html_render_theme_factory.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reader_display_settings_sheet.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reader_delayed_loading_boundary.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reader_background.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reader_html_document_view.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reader_html_paged_surface.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reader_page_motion.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reader_chapter_interactions_button.dart';
import 'package:y300/features/thread/domain/models/thread_image_open_models.dart';
import 'package:y300/features/content_rendering_shared/content_rendering.dart';
import 'package:y300/features/thread/presentation/thread_detail_page.dart';
import 'package:y300/features/thread/presentation/thread_image_lightbox_page.dart';
import 'package:y300/shared/widgets/image_lightbox/image_lightbox_page.dart';
import 'package:y300/features/thread/presentation/widgets/thread_detail_theme.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/link_copy_feedback.dart';
import 'package:y300/shared/widgets/reader_content_region.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';

const _progressDiagnostics = NovelReaderProgressDiagnostics();

class NovelReaderPage extends ConsumerWidget {
  const NovelReaderPage({
    super.key,
    required this.novelId,
    required this.initialEpisodeId,
    this.openPolicy = NovelEpisodeOpenPolicy.resumeLastRead,
  });

  final String novelId;
  final String initialEpisodeId;
  final NovelEpisodeOpenPolicy openPolicy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      novelReaderControllerProvider(
        NovelReaderArgs(
          novelId: novelId,
          episodeId: initialEpisodeId,
          openPolicy: openPolicy,
        ),
      ),
    );
    final preferences =
        state.value?.preferences ?? NovelReaderPreferences.defaults();
    return ActiveReaderHost(
      target: (
        module: ActiveReaderModule.novel,
        workId: novelId,
        episodeId: state.value?.currentEpisode.episodeId ?? initialEpisodeId,
      ),
      child: ReaderContentRegion(
        backgroundColor: const NovelReaderThemeResolver()
            .resolve(
              preferences: preferences,
              theme: Theme.of(context),
              eInkMode: EInkModeScope.of(context),
            )
            .background,
        child: _NovelReaderContent(
          novelId: novelId,
          initialEpisodeId: initialEpisodeId,
          openPolicy: openPolicy,
        ),
      ),
    );
  }
}

class _NovelReaderContent extends ConsumerStatefulWidget {
  const _NovelReaderContent({
    required this.novelId,
    required this.initialEpisodeId,
    required this.openPolicy,
  });
  final String novelId;
  final String initialEpisodeId;
  final NovelEpisodeOpenPolicy openPolicy;
  @override
  ConsumerState<_NovelReaderContent> createState() => _NovelReaderPageState();
}

class _NovelReaderPageState extends ConsumerState<_NovelReaderContent>
    with WidgetsBindingObserver
    implements EInkPageHandler {
  late final NovelReaderScrollController _scrollController;
  NovelReadingBodyGeometry? _bodyGeometry;
  String? _bodyGeometryOwner;
  int _bodyContentRevision = 0;
  bool _readingObservationScheduled = false;
  bool _imagesReady = true;
  bool _readingScrolling = false;
  bool _userScrollActive = false;
  bool _resumed = true;
  late final ReaderOverlayController _overlayController;
  late final ReaderGestureCoordinator _readerGestureCoordinator;
  late final NovelReaderPagedNavigationController _pagedNavigationController;
  late final NovelReaderVerticalTapTurnCoordinator _verticalTapTurn;
  late final EInkPagingRouter _hardwarePageKeysRouter;
  ProviderSubscription<AsyncValue<bool>>? _hardwarePageKeysSetting;
  bool _displaySettingsOpen = false;
  final NovelReaderThemeResolver _themeResolver =
      const NovelReaderThemeResolver();
  final NovelReaderTypographyResolver _typographyResolver =
      const NovelReaderTypographyResolver();
  final NovelReaderProgressPolicy _progressPolicy =
      const NovelReaderProgressPolicy();
  NovelReaderPaginationSessionCache _paginationSessionCache =
      NovelReaderPaginationSessionCache();
  NovelReaderController? _paginationSessionController;
  NovelReaderPreparedChapterCache get _preparedChapterCache =>
      _paginationSessionCache.preparedChapterCache;
  NovelReaderDisplayPreferencesCoordinator? _displayPreferencesCoordinator;
  NovelReaderController? _displayPreferencesOwner;
  Future<void>? _displayCommitTail;
  NovelReaderController? _fontRepairOwner;
  String? _fontRepairId;
  int _readerSemanticsSuspendCount = 0;
  final _verticalSession = NovelReaderVerticalSessionCoordinator();
  Object? _verticalSeekRequest;
  bool _isProgrammaticScrollChange = false;
  bool _allowPopAfterProgressFlush = false;
  bool _isHandlingPop = false;
  int _pageSeekSerial = 0;
  int _chapterEntrySerial = 0;
  NovelReaderChapterEntryRequest? _pendingChapterEntryRequest;
  NovelReaderPageSeekRequest? _pendingPageSeekRequest;
  NovelReaderPaginationPosition? _pagedPosition;
  double? _progressSliderPreview;
  bool _isProgressSeekInFlight = false;
  String? _progressControlOwner;
  String? _readyReaderSurfaceIdentity;
  NovelReaderConversionPosition? _conversionPosition;
  final _postRouteSession = ThreadPostNavigationSession();
  String? _postRouteOwner;
  String? _chapterInteractionsPendingOwner;
  ThreadPostTarget? _chapterInteractionsPendingTarget;
  final ValueNotifier<bool> _verticalDockVisible = ValueNotifier<bool>(false);
  String? _verticalDockIdentity;
  String? _pendingVerticalDockIdentity;
  bool _verticalDockUpdateScheduled = false;
  final ValueNotifier<NovelReaderVerticalPageMetrics?> _verticalPageMetrics =
      ValueNotifier<NovelReaderVerticalPageMetrics?>(null);
  NovelReaderVerticalPageMetrics? _lastVerticalPageMetrics;
  double _verticalLineHeight = 0;

  bool get _hasRestoredOffset => _verticalSession.hasRestoredOffset;

  bool get _isReadingVisible =>
      _resumed &&
      _readerSemanticsSuspendCount == 0 &&
      (ModalRoute.of(context)?.isCurrent ?? true);

  NovelReaderArgs get _args => NovelReaderArgs(
    novelId: widget.novelId,
    episodeId: widget.initialEpisodeId,
    openPolicy: widget.openPolicy,
  );

  @override
  void initState() {
    super.initState();
    _progressDiagnostics.log(
      'page_open',
      fields: <String, Object?>{
        'novelId': widget.novelId,
        'episodeId': widget.initialEpisodeId,
        'openPolicy': widget.openPolicy.name,
      },
    );
    WidgetsBinding.instance.addObserver(this);
    _overlayController = ReaderOverlayController();
    _readerGestureCoordinator = ReaderGestureCoordinator(
      doubleTapTimeout: ReaderPagedTurnMotion.tapConfirmationDelay,
    );
    _pagedNavigationController = NovelReaderPagedNavigationController();
    _scrollController = NovelReaderScrollController()..addListener(_onScroll);
    _verticalTapTurn = NovelReaderVerticalTapTurnCoordinator(
      scrollController: _scrollController,
    );
    _hardwarePageKeysRouter = ref.read(eInkPagingRouterProvider);
    _hardwarePageKeysRouter.register(this, this);
    _hardwarePageKeysSetting = ref.listenManual<AsyncValue<bool>>(
      hardwarePageKeysEnabledProvider,
      (previous, next) => _syncHardwarePageKeys(next.value ?? false),
      fireImmediately: true,
    );
    _resumed =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  void _syncHardwarePageKeys(bool enabled) {
    _hardwarePageKeysRouter.setHardwareKeysEnabled(enabled);
  }

  @override
  void pageUp() => _onHardwarePageKey(HardwarePageKeyDirection.previous);

  @override
  void pageDown() => _onHardwarePageKey(HardwarePageKeyDirection.next);

  /// 当前是否还能向上一页/上一屏翻动。
  ///
  /// 硬件键路由只用它决定是否显示/启用翻页入口，实际翻页仍走 [pageUp]；
  /// 状态未知（分页数未定、滚动未附着）时返回 false。
  @override
  bool get canPageUp => _canPage(HardwarePageKeyDirection.previous);

  @override
  bool get canPageDown => _canPage(HardwarePageKeyDirection.next);

  bool _resolveHardwareKeyBackward(
    NovelReaderViewState current,
    HardwarePageKeyDirection direction,
  ) {
    final mode =
        ref.read(hardwarePageKeyDirectionModeProvider).value ??
        HardwarePageKeyDirectionMode.fixed;
    return !resolveHardwarePageKeyForward(
      direction: direction,
      mode: mode,
      isRtlReadingMode:
          current.preferences.flowMode == NovelReaderFlowMode.pagedRtl,
    );
  }

  bool _canPage(HardwarePageKeyDirection direction) {
    if (!mounted) return false;
    final current = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    if (current == null || current.transition != null) return false;
    final backward = _resolveHardwareKeyBackward(current, direction);
    if (current.preferences.flowMode == NovelReaderFlowMode.vertical) {
      if (!_scrollController.hasClients) return false;
      final p = _scrollController.position;
      if (!p.hasContentDimensions || !p.hasViewportDimension) return false;
      return backward
          ? p.pixels > p.minScrollExtent + _pageEdgeTolerance
          : p.pixels < p.maxScrollExtent - _pageEdgeTolerance;
    }
    final pos = _pagedPosition;
    if (pos == null || !pos.isPageCountFinal) return false;
    if (pos.episodeId != current.currentEpisode.episodeId) return false;
    return backward ? pos.pageIndex > 0 : pos.pageIndex < pos.pageCount - 1;
  }

  static const double _pageEdgeTolerance = 0.5;

  void _onHardwarePageKey(HardwarePageKeyDirection direction) {
    if (!mounted) return;
    final current = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    if (current == null || current.transition != null) return;
    final backward = _resolveHardwareKeyBackward(current, direction);
    if (current.preferences.flowMode == NovelReaderFlowMode.vertical) {
      _turnVerticalByTap(backward: backward);
      return;
    }
    _turnPaged(backward: backward);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncReadingVisibility();
    _syncHardwarePageKeysVisibility();
  }

  /// 路由不在最上层或 tab 被 TickerMode 停用时，实体键让给前景页面。
  void _syncHardwarePageKeysVisibility() {
    if (!mounted) return;
    final visible =
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        TickerMode.valuesOf(context).enabled;
    _hardwarePageKeysRouter.setVisible(this, visible);
  }

  void _syncReadingVisibility() {
    if (!mounted) return;
    ref
        .read(novelReaderControllerProvider(_args).notifier)
        .updateReadingVisibility(
          frontmost:
              (ModalRoute.of(context)?.isCurrent ?? true) &&
              _readerSemanticsSuspendCount == 0,
          resumed: _resumed,
        );
    _observeReadingSurface();
  }

  @override
  void dispose() {
    _hardwarePageKeysSetting?.close();
    _hardwarePageKeysRouter.unregister(this);
    _verticalPageMetrics.dispose();
    _paginationSessionCache.dispose();
    _verticalDockVisible.dispose();
    _postRouteSession.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _overlayController.dispose();
    _readerGestureCoordinator.dispose();
    _pagedNavigationController.dispose();
    _retireDisplayPreferencesCoordinator();
    _verticalTapTurn.dispose();
    _verticalSession.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    if (!_resumed) {
      ref
          .read(novelReaderControllerProvider(_args).notifier)
          .cancelPendingCompletion();
      unawaited(() async {
        try {
          await _saveVisibleProgressNow(reason: 'lifecycle_${state.name}');
        } finally {
          if (mounted) _syncReadingVisibility();
        }
      }());
    } else {
      _syncReadingVisibility();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(hardwarePageKeyDirectionModeProvider);
    final readerProvider = novelReaderControllerProvider(_args);
    ref.listen(readerProvider, (previous, next) {
      if (previous?.asData?.value.readingAuthorityRevision !=
              next.asData?.value.readingAuthorityRevision ||
          previous?.asData?.value.readingSurfaceRevision !=
              next.asData?.value.readingSurfaceRevision) {
        _pagedPosition = null;
        // A source route/reset supplied a newer public position. A visible
        // hint from before that handoff must not override its restore target.
        _conversionPosition = null;
      }
      if (next.isLoading) {
        _retireDisplayPreferencesCoordinator();
        _retireVerticalSession(preserveContentProof: true);
      } else {
        final current = next.asData?.value;
        if (current != null) {
          _verticalSession.observeSurface(_readerSurfaceIdentity(current));
        }
        final session = _verticalSession.session;
        if (session != null &&
            (current == null ||
                current.transition != null ||
                _readerSurfaceIdentity(current) != session.surfaceIdentity)) {
          _suspendVerticalSurface(
            preserveReady:
                current?.transition != null &&
                _readerSurfaceIdentity(current!) == session.surfaceIdentity,
          );
        }
      }
    });
    final state = ref.watch(readerProvider);
    final controller = ref.read(readerProvider.notifier);
    _bindPaginationCacheSession(controller);
    if (state.isLoading) {
      _retireDisplayPreferencesCoordinator();
      _retireVerticalSession(preserveContentProof: true);
    } else {
      _displayPreferencesCoordinatorFor(controller);
    }
    final imageReferer = ref.watch(forumImageRefererProvider);
    final externalLauncher = ref.watch(forumWebViewExternalLauncherProvider);
    final fullscreenEnabled =
        ref.watch(readerFullscreenEnabledProvider).value ?? true;

    final loadedViewState = state.asData?.value;
    final readerChromePalette =
        loadedViewState != null &&
            NovelReaderThemeResolver.effectivePreset(
                  loadedViewState.preferences.themePreset,
                  eInkMode: _eInkModeEnabled,
                ) !=
                NovelReaderThemePreset.followApp
        ? _panelPaletteFor(loadedViewState)
        : null;

    return ReaderImmersiveScope(
      enabled: fullscreenEnabled,
      holdWhenRouteCovered: _displaySettingsOpen,
      child: PopScope<void>(
        canPop: _allowPopAfterProgressFlush,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) {
            return;
          }
          unawaited(_flushProgressAndPop());
        },
        child: ReaderChromeThemeScope(
          palette: readerChromePalette,
          builder: (readerContext) => Scaffold(
            floatingActionButton: loadedViewState == null
                ? null
                : _buildChapterInteractionsDock(readerContext, loadedViewState),
            floatingActionButtonLocation: ReaderCornerDockLocation(
              ref
                      .watch(novelChapterInteractionsDockControllerProvider)
                      .value
                      ?.side ??
                  ReaderCornerDockSide.right,
            ),
            floatingActionButtonAnimator:
                FloatingActionButtonAnimator.noAnimation,
            body: state.when(
              skipLoadingOnRefresh: false,
              skipLoadingOnReload: false,
              loading: () {
                _verticalSession.retire();
                _readyReaderSurfaceIdentity = null;
                final backgroundColor = Theme.of(context).colorScheme.surface;
                return NovelReaderDelayedLoadingBoundary(
                  identity: 'initial-reader-load',
                  isLoading: true,
                  backgroundColor: backgroundColor,
                  child: ColoredBox(color: backgroundColor),
                );
              },
              error: (error, _) {
                _verticalSession.retire();
                return NovelReaderErrorView(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(novelReaderControllerProvider(_args)),
                  onUpdateWork: () => _updateWorkFromErrorView(),
                  onOpenThread: () => _openFallbackSourceThread(),
                );
              },
              data: (viewState) {
                _scheduleFontReferenceRepair(viewState, controller);
                final readerSurfaceIdentity = _readerSurfaceIdentity(viewState);
                if (viewState.preferences.flowMode ==
                        NovelReaderFlowMode.vertical ||
                    _conversionPosition?.chapter.episodeId !=
                        viewState.currentEpisode.episodeId ||
                    _conversionPosition?.rawHtml !=
                        viewState.currentContent.rawHtml) {
                  _conversionPosition = null;
                }
                if (_postRouteOwner != readerSurfaceIdentity) {
                  _postRouteOwner = readerSurfaceIdentity;
                  _postRouteSession.invalidate();
                  _chapterInteractionsPendingOwner = null;
                  _chapterInteractionsPendingTarget = null;
                } else if (_chapterInteractionsPendingOwner ==
                        readerSurfaceIdentity &&
                    _chapterInteractionsPendingTarget !=
                        _chapterInteractionsTarget(viewState)) {
                  _postRouteSession.invalidate();
                  _chapterInteractionsPendingOwner = null;
                  _chapterInteractionsPendingTarget = null;
                }
                final paginationGeometryOwner = readerSurfaceIdentity;
                if (_progressControlOwner != paginationGeometryOwner) {
                  _readerGestureCoordinator.cancelPendingTap();
                  _progressControlOwner = paginationGeometryOwner;
                  _pagedPosition = null;
                  _bodyGeometry = null;
                  _bodyGeometryOwner = null;
                  _imagesReady = true;
                  _readingScrolling = false;
                  _userScrollActive = false;
                  _pendingPageSeekRequest = null;
                  _progressSliderPreview = null;
                  _isProgressSeekInFlight = false;
                  _clearVerticalPageMetrics();
                  // The owner flips exactly when a switched-to chapter arrives, so
                  // an entry request for *this* episode is the one that just landed
                  // and must survive. Anything else means the reader went somewhere
                  // that request no longer describes (catalog jump, mode switch).
                  if (_pendingChapterEntryRequest?.episodeId !=
                      viewState.currentEpisode.episodeId) {
                    _pendingChapterEntryRequest = null;
                  }
                }
                if (_verticalSession.session?.surfaceIdentity !=
                    readerSurfaceIdentity) {
                  _scrollController.cancelRestore();
                  _verticalSeekRequest = null;
                  _isProgrammaticScrollChange = false;
                  _verticalTapTurn.retire();
                  final session = _verticalSession.bind(
                    surfaceIdentity: readerSurfaceIdentity,
                    episodeId: viewState.currentEpisode.episodeId,
                    isTransitioning: viewState.transition != null,
                  );
                  if (viewState.preferences.flowMode ==
                          NovelReaderFlowMode.vertical &&
                      _verticalSession.contentReady) {
                    _scheduleVerticalRestoreAttempt(
                      session: session,
                      trigger: 'content_resume',
                    );
                  } else if (_verticalSession.terminalReady) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_isCurrentVerticalSession(session)) {
                        _markReaderSurfaceReady(session.surfaceIdentity);
                      }
                    });
                  }
                  _progressDiagnostics.log(
                    'surface_owner',
                    fields: <String, Object?>{
                      'novelId': widget.novelId,
                      'owner': session.owner,
                      'openPolicy': widget.openPolicy.name,
                      'snapshotOffset': viewState.progressSnapshot.scrollOffset
                          .toStringAsFixed(2),
                      'snapshotPercent': viewState
                          .progressSnapshot
                          .progressPercent
                          .toStringAsFixed(4),
                      'snapshotFlowMode':
                          viewState.progressSnapshot.flowMode.name,
                    },
                  );
                }
                final theme = Theme.of(context);
                final palette = _themeResolver.resolve(
                  preferences: viewState.preferences,
                  theme: theme,
                  eInkMode: _eInkModeEnabled,
                );
                final typography = _typographyResolver.resolve(
                  preferences: viewState.preferences,
                  resolvedFont: viewState.bodyFont,
                  theme: theme,
                  palette: palette,
                );
                final readerIsLoading =
                    viewState.transition != null ||
                    _readyReaderSurfaceIdentity != readerSurfaceIdentity;
                final mediaQuery = MediaQuery.of(context);
                final contentTopInset = viewState.preferences.safeAreaEnabled
                    ? mediaQuery.viewPadding.top
                    : (fullscreenEnabled ? 0.0 : mediaQuery.padding.top);
                final contentBottomInset =
                    ReaderReadingStatusBarLayout.heightForVariant(
                      context,
                      _readingStatusBarVariant,
                    );
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: _readerSystemUiOverlayStyle(palette),
                  child: NovelReaderBackground(
                    palette: palette,
                    child: Builder(
                      builder: (context) {
                        final isVertical =
                            viewState.preferences.flowMode ==
                            NovelReaderFlowMode.vertical;
                        // Text-only vertical mode has no double-tap zoom surface;
                        // keeping the window would collapse rapid taps into one.
                        _readerGestureCoordinator.doubleTapEnabled =
                            !isVertical;
                        final reader = ReaderOverlayScaffold(
                          controller: _overlayController,
                          gestureCoordinator: _readerGestureCoordinator,
                          topBar: _buildTopBarConfig(viewState),
                          bottomBar: _buildBottomBarConfig(
                            viewState,
                            controller,
                          ),
                          persistentFooter: _buildPersistentFooter(
                            viewState,
                            palette,
                          ),
                          bottomSafeFraction: 0,
                          onLeftTap: isVertical
                              ? () => _turnVerticalByTap(backward: true)
                              : () => _turnPagedByPhysicalTap(
                                  surfaceIdentity: readerSurfaceIdentity,
                                  isLeftTap: true,
                                ),
                          onRightTap: isVertical
                              ? () => _turnVerticalByTap(backward: false)
                              : () => _turnPagedByPhysicalTap(
                                  surfaceIdentity: readerSurfaceIdentity,
                                  isLeftTap: false,
                                ),
                          child: _buildReaderList(
                            viewState,
                            typography,
                            const NovelForumHtmlRenderThemeFactory()
                                .fromPalette(palette),
                            imageReferer,
                            externalLauncher,
                            surfaceIdentity: readerSurfaceIdentity,
                            contentTopInset: contentTopInset,
                            contentBottomInset: contentBottomInset,
                          ),
                        );
                        final loadingIdentity =
                            viewState.transition?.targetEpisodeId ??
                            viewState.currentEpisode.episodeId;
                        return NovelReaderDelayedLoadingBoundary(
                          identity: loadingIdentity,
                          isLoading: readerIsLoading,
                          backgroundColor: palette.background,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                // Keep a stable semantics parent while a native
                                // route temporarily excludes the cached reader tree.
                                child: Semantics(
                                  container: true,
                                  child: ExcludeSemantics(
                                    excluding: _readerSemanticsSuspendCount > 0,
                                    child: KeyedSubtree(
                                      key: ValueKey<String>(
                                        readerSurfaceIdentity,
                                      ),
                                      child: reader,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  String _readerSurfaceIdentity(NovelReaderViewState viewState) {
    // 翻页动效变化沿用正文实例和已有的位置确认。
    final surfacePreferences = viewState.renderPreferences.copyWith(
      pageEffect: NovelReaderPageEffect.slide,
      pageSpeed: NovelReaderPageSpeed.standard,
    );
    return '${viewState.currentEpisode.episodeId}|'
        '${viewState.readingSurfaceRevision}|'
        '${viewState.document.rawHtmlHash}|'
        '${viewState.preferences.flowMode.name}|'
        '${surfacePreferences.hashCode}|'
        '${viewState.bodyFont.cacheKey}';
  }

  void _suspendVerticalSurface({
    bool preserveReady = false,
    bool preserveContentProof = false,
  }) {
    final offset = _hasRestoredOffset && _scrollController.hasClients
        ? _scrollController.offset
        : null;
    _scrollController.cancelRestore();
    if (preserveContentProof) {
      _verticalSession.retire(preserveContentProof: true);
    } else if (preserveReady) {
      _verticalSession.suspendForChapterTransition(visibleOffset: offset);
    } else {
      _verticalSession.retireSurface();
    }
    if (_verticalSeekRequest != null) {
      _isProgressSeekInFlight = false;
      _progressSliderPreview = null;
      _verticalSeekRequest = null;
    }
    _isProgrammaticScrollChange = false;
    _readyReaderSurfaceIdentity = null;
  }

  void _retireVerticalSession({bool preserveContentProof = false}) {
    _suspendVerticalSurface(preserveContentProof: preserveContentProof);
    if (!preserveContentProof) {
      _verticalSession.retire();
    }
  }

  bool _isCurrentVerticalSession(NovelReaderVerticalSessionToken session) {
    if (!mounted || !_verticalSession.isCurrent(session)) return false;
    final state = ref.read(novelReaderControllerProvider(_args));
    if (state.isLoading) return false;
    final current = state.asData?.value;
    return current != null &&
        current.transition == null &&
        current.preferences.flowMode == NovelReaderFlowMode.vertical &&
        _readerSurfaceIdentity(current) == session.surfaceIdentity;
  }

  bool _isSuspendedVerticalContent(NovelReaderVerticalSessionToken session) {
    if (!mounted) return false;
    final state = ref.read(novelReaderControllerProvider(_args));
    if (state.isLoading) return false;
    final current = state.asData?.value;
    return current != null &&
        current.transition != null &&
        current.preferences.flowMode == NovelReaderFlowMode.vertical &&
        _readerSurfaceIdentity(current) == session.surfaceIdentity;
  }

  void _markReaderSurfaceReady(String identity) {
    if (!_isCurrentReaderSurface(identity) ||
        _readyReaderSurfaceIdentity == identity) {
      return;
    }
    setState(() {
      _readyReaderSurfaceIdentity = identity;
    });
    _scheduleVerticalDockUpdate(identity);
    _publishPagedPosition();
    _observeReadingSurface();
  }

  bool _isCurrentReaderSurface(String identity) {
    if (!mounted) {
      return false;
    }
    final state = ref.read(novelReaderControllerProvider(_args));
    if (state.isLoading) return false;
    final current = state.asData?.value;
    return current != null &&
        current.transition == null &&
        _readerSurfaceIdentity(current) == identity;
  }

  void _turnPagedByPhysicalTap({
    required String surfaceIdentity,
    required bool isLeftTap,
  }) {
    if (!mounted) {
      return;
    }
    final current = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    if (current == null) {
      return;
    }
    final isRtl = current.preferences.flowMode == NovelReaderFlowMode.pagedRtl;
    _turnPaged(
      backward: isRtl ? !isLeftTap : isLeftTap,
      expectedSurfaceIdentity: surfaceIdentity,
    );
  }

  /// 分页翻页的统一入口：触摸点按与硬件键只负责把方向翻译成 backward。
  void _turnPaged({required bool backward, String? expectedSurfaceIdentity}) {
    if (!mounted) {
      return;
    }
    final current = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    if (current == null ||
        current.transition != null ||
        current.preferences.flowMode == NovelReaderFlowMode.vertical ||
        (expectedSurfaceIdentity != null &&
            _readerSurfaceIdentity(current) != expectedSurfaceIdentity)) {
      return;
    }
    if (backward) {
      _pagedNavigationController.turnPrevious();
    } else {
      _pagedNavigationController.turnNext();
    }
  }

  /// 运行时墨水屏模式；全量模式下不得触发 EPDC 通道消息。
  bool get _eInkModeEnabled => EInkModeScope.of(context);

  Future<void> _triggerEInkPageRipple({required bool forward}) async {
    if (!mounted || !_eInkModeEnabled) {
      return;
    }
    await ref
        .read(einkPageRippleServiceProvider)
        .triggerPageRippleBounded(
          forward: forward,
          speed: EInkRippleSpeed.standard,
        );
  }

  void _turnVerticalByTap({required bool backward}) {
    final current = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    final session = _verticalSession.session;
    if (current == null ||
        session == null ||
        current.transition != null ||
        current.preferences.flowMode != NovelReaderFlowMode.vertical ||
        !_isCurrentVerticalSession(session) ||
        !_verticalSession.contentReady ||
        !_hasRestoredOffset ||
        _readerSurfaceIdentity(current) != session.surfaceIdentity ||
        !_scrollController.hasClients) {
      return;
    }
    final geometry = _bodyGeometry;
    final viewport =
        geometry != null &&
            geometry.isUsable &&
            _bodyGeometryOwner == session.surfaceIdentity
        ? geometry.effectiveViewportHeight
        : _scrollController.position.viewportDimension;
    // 与翻页模式一致：一次前进一个阅读视口，并使用同一档位的时长与曲线。
    final step = viewport;
    if (!step.isFinite || step <= 0) {
      return;
    }
    _overlayController.hideMenu();
    final animationsDisabled = AppMotion.reduceMotion(context);
    final effect = current.preferences.pageEffect;
    _verticalTapTurn.turn(
      direction: backward
          ? NovelReaderVerticalTurnDirection.backward
          : NovelReaderVerticalTurnDirection.forward,
      step: step,
      duration: animationsDisabled
          ? Duration.zero
          : NovelReaderPageMotion.duration(
              effect,
              current.preferences.pageSpeed,
            ),
      curve: NovelReaderPageMotion.curve(effect),
      beforeJump: _eInkModeEnabled
          ? () => _triggerEInkPageRipple(forward: !backward)
          : null,
      onCommitted: _commitVerticalTapReadingProgress,
    );
  }

  void _commitVerticalTapReadingProgress() {
    if (!mounted || !_scrollController.hasClients) {
      return;
    }
    final session = _verticalSession.session;
    final current = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    if (current == null ||
        session == null ||
        !_isCurrentVerticalSession(session) ||
        current.preferences.flowMode != NovelReaderFlowMode.vertical ||
        _readerSurfaceIdentity(current) != session.surfaceIdentity) {
      return;
    }
    unawaited(
      ref
          .read(novelReaderControllerProvider(_args).notifier)
          .onScrollOffsetChanged(
            _scrollController.offset,
            maxScrollExtent: _scrollController.position.maxScrollExtent,
            bodySnapshot: _visibleBodySnapshot(current),
          ),
    );
  }

  void _cancelPendingReaderTap() {
    _readerGestureCoordinator.cancelPendingTap();
    _verticalTapTurn.retire();
  }

  void _publishVerticalPageMetrics() {
    if (!mounted) return;
    final viewState = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    final geometry = _bodyGeometry;
    if (viewState == null ||
        geometry == null ||
        viewState.transition != null ||
        viewState.preferences.flowMode != NovelReaderFlowMode.vertical ||
        !_scrollController.hasClients ||
        _bodyGeometryOwner != _readerSurfaceIdentity(viewState)) {
      _clearVerticalPageMetrics();
      return;
    }
    final metrics = NovelReaderVerticalPageMetrics.compute(
      bodyTop: geometry.bodyTop,
      bodyHeight: geometry.bodyHeight,
      viewportTop: _scrollController.offset,
      viewportHeight: _scrollController.position.viewportDimension,
      lineHeight: _verticalLineHeight,
      finalBoundaryKnown: geometry.finalBoundaryKnown,
    );
    if (_lastVerticalPageMetrics == metrics) return;
    _lastVerticalPageMetrics = metrics;
    _verticalPageMetrics.value = metrics;
  }

  void _clearVerticalPageMetrics() {
    _lastVerticalPageMetrics = null;
    if (!mounted || _verticalPageMetrics.value == null) return;
    // The page itself may be resetting its reading window during build.
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _verticalPageMetrics.value = null;
      });
      return;
    }
    _verticalPageMetrics.value = null;
  }

  Widget _buildPersistentFooter(
    NovelReaderViewState viewState,
    NovelReaderPalette palette,
  ) {
    if (viewState.preferences.flowMode == NovelReaderFlowMode.vertical) {
      return ValueListenableBuilder<NovelReaderVerticalPageMetrics?>(
        valueListenable: _verticalPageMetrics,
        builder: (context, metrics, _) =>
            _buildReadingStatusBar(viewState, palette, metrics),
      );
    }
    return _buildReadingStatusBar(viewState, palette, null);
  }

  Widget _buildReadingStatusBar(
    NovelReaderViewState viewState,
    NovelReaderPalette palette,
    NovelReaderVerticalPageMetrics? verticalMetrics,
  ) {
    return ReaderReadingStatusBar(
      status: _buildReadingStatus(viewState, verticalMetrics),
      background: palette.background,
      foreground: palette.controlMuted,
      progressForeground: palette.controlForeground,
      variant: _readingStatusBarVariant,
    );
  }

  ReaderReadingStatusBarVariant get _readingStatusBarVariant => _eInkModeEnabled
      ? ReaderReadingStatusBarVariant.eInk
      : ReaderReadingStatusBarVariant.standard;

  ReaderReadingStatus _buildReadingStatus(
    NovelReaderViewState viewState,
    NovelReaderVerticalPageMetrics? verticalMetrics,
  ) {
    final l10n = AppLocalizations.of(context);
    final episodeIndex = viewState.currentEpisodeIndex;
    final title = viewState.currentEpisode.episodeTitle;
    final leading = episodeIndex >= 0 && viewState.episodes.isNotEmpty
        ? l10n.novelReadingStatusChapter(
            episodeIndex + 1,
            viewState.episodes.length,
          )
        : '';

    if (viewState.preferences.flowMode == NovelReaderFlowMode.vertical) {
      if (verticalMetrics == null) {
        final pending = l10n.novelPageCountPending;
        return ReaderReadingStatus(
          leading: leading,
          trailing: pending,
          title: title,
          semanticsLabel: [
            leading,
            pending,
          ].where((value) => value.isNotEmpty).join('，'),
        );
      }
      final percent = (verticalMetrics.progress * 100)
          .round()
          .clamp(0, 100)
          .toInt();
      final trailing = verticalMetrics.remainingPages <= 0
          ? l10n.novelReadingStatusVerticalEnd(percent)
          : verticalMetrics.isEstimate
          ? l10n.novelReadingStatusVerticalApprox(
              percent,
              verticalMetrics.remainingPages,
            )
          : l10n.novelReadingStatusVertical(
              percent,
              verticalMetrics.remainingPages,
            );
      return ReaderReadingStatus(
        leading: leading,
        trailing: trailing,
        title: title,
        semanticsLabel: [
          leading,
          trailing,
        ].where((value) => value.isNotEmpty).join('，'),
      );
    }

    final position = _pagedPosition;
    final matches =
        position != null &&
        position.episodeId == viewState.currentEpisode.episodeId;
    final isFinal = matches && position.isPageCountFinal;
    final total = isFinal ? position.pageCount : null;
    final pageIndex = matches
        ? position.pageIndex
        : viewState.progressSnapshot.pageIndex;
    final currentPage = pageIndex + 1;
    final String trailing;
    if (!isFinal || total == null || total <= 0) {
      trailing = l10n.novelReadingStatusPagedPending(currentPage);
    } else {
      trailing = l10n.novelReadingStatusPaged(currentPage, total);
    }
    return ReaderReadingStatus(
      leading: leading,
      trailing: trailing,
      title: title,
      semanticsLabel: [
        leading,
        trailing,
      ].where((value) => value.isNotEmpty).join('，'),
    );
  }

  SystemUiOverlayStyle _readerSystemUiOverlayStyle(NovelReaderPalette palette) {
    final isDark =
        ThemeData.estimateBrightnessForColor(palette.background) ==
        Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );
  }

  ReaderTopBarConfig _buildTopBarConfig(NovelReaderViewState viewState) {
    final l10n = AppLocalizations.of(context);
    return ReaderTopBarConfig(
      title: _novelTitle(viewState),
      subtitle: NovelTextResolver.chapterTitle(
        l10n,
        viewState.currentEpisode.episodeTitle,
        viewState.currentEpisode.sourceTid,
      ),
      onBack: () => _popReader(),
      actions: [
        ReaderToolbarAction(
          id: 'bookmark',
          icon: viewState.hasCurrentEpisodeBookmark
              ? Icons.bookmark
              : Icons.bookmark_border,
          label: viewState.hasCurrentEpisodeBookmark
              ? l10n.novelBookmarkRemove
              : l10n.novelBookmarkAdd,
          onPressed: () => _toggleEpisodeBookmark(viewState),
        ),
        ReaderToolbarAction(
          id: 'open-thread',
          icon: Icons.open_in_new,
          label: l10n.novelOpenSourceThread,
          onPressed: () => _openSourceThread(viewState),
        ),
      ],
    );
  }

  ReaderBottomBarConfig _buildBottomBarConfig(
    NovelReaderViewState viewState,
    NovelReaderController controller,
  ) {
    return ReaderBottomBarConfig(
      progress: _buildProgressConfig(viewState, controller),
      actions: _buildBottomActions(viewState, controller),
    );
  }

  ReaderProgressConfig _buildProgressConfig(
    NovelReaderViewState viewState,
    NovelReaderController controller,
  ) {
    final l10n = AppLocalizations.of(context);
    final isLocked = viewState.transition != null || _isProgressSeekInFlight;
    final onPrevious = viewState.hasPreviousEpisode
        ? () => unawaited(_openDifferentEpisode(controller.goToPreviousEpisode))
        : null;
    final onNext = viewState.hasNextEpisode
        ? () => unawaited(_openDifferentEpisode(controller.goToNextEpisode))
        : null;
    if (viewState.preferences.flowMode == NovelReaderFlowMode.vertical) {
      final fraction =
          (_progressSliderPreview ?? viewState.progressSnapshot.progressPercent)
              .clamp(0.0, 1.0)
              .toDouble();
      return ReaderProgressConfig.continuous(
        value: fraction,
        leadingLabel: '${(fraction * 100).floor()}%',
        trailingLabel: '100%',
        interactionLocked: isLocked,
        previousEnabled: viewState.hasPreviousEpisode && !isLocked,
        nextEnabled: viewState.hasNextEpisode && !isLocked,
        onPrevious: onPrevious,
        onNext: onNext,
        onChangeStart: _previewProgressSlider,
        onChanged: _previewProgressSlider,
        onChangeEnd: (value) =>
            unawaited(_seekVerticalProgress(value, viewState, controller)),
      );
    }

    final position = _pagedPosition;
    final isFinal =
        position?.episodeId == viewState.currentEpisode.episodeId &&
        position?.isPageCountFinal == true;
    final total = isFinal
        ? position!.pageCount
        : (viewState.progressSnapshot.pageCount ?? 1);
    final currentIndex =
        (_progressSliderPreview?.round() ??
                (position?.pageIndex ?? viewState.progressSnapshot.pageIndex))
            .clamp(0, total - 1)
            .toInt();
    return ReaderProgressConfig.discrete(
      current: currentIndex + 1,
      total: total,
      leadingLabel: '${currentIndex + 1}',
      trailingLabel: isFinal ? '$total' : l10n.novelPageCountPending,
      sliderEnabled: isFinal,
      interactionLocked: isLocked,
      reversed: viewState.preferences.flowMode == NovelReaderFlowMode.pagedRtl,
      previousEnabled: viewState.hasPreviousEpisode && !isLocked,
      nextEnabled: viewState.hasNextEpisode && !isLocked,
      onPrevious: onPrevious,
      onNext: onNext,
      onChangeStart: _previewProgressSlider,
      onChanged: _previewProgressSlider,
      onChangeEnd: (value) => _seekPagedProgress(value, viewState),
    );
  }

  List<ReaderToolbarAction> _buildBottomActions(
    NovelReaderViewState viewState,
    NovelReaderController controller,
  ) {
    final l10n = AppLocalizations.of(context);
    final surfaceIdentity = _readerSurfaceIdentity(viewState);
    return [
      if (_chapterInteractionsTarget(viewState) != null)
        ReaderToolbarAction(
          id: 'chapter-interactions',
          icon: Icons.rate_review_outlined,
          label: _chapterInteractionsPendingOwner == surfaceIdentity
              ? l10n.novelOpeningChapterInteractions
              : l10n.novelViewChapterInteractions,
          enabled: _chapterInteractionsPendingOwner != surfaceIdentity,
          onPressed: () => _openChapterInteractions(surfaceIdentity),
        ),
      ReaderToolbarAction(
        id: 'catalog',
        icon: Icons.format_list_bulleted,
        label: l10n.novelCatalog,
        onPressed: () => _showChapterListSheet(viewState, controller),
      ),
      ReaderToolbarAction(
        id: 'display',
        icon: Icons.tune,
        label: l10n.novelDisplay,
        onPressed: () => _showDisplaySettingsSheet(viewState, controller),
      ),
    ];
  }

  void _previewProgressSlider(double value) {
    if (!mounted) {
      return;
    }
    setState(() {
      _progressSliderPreview = value;
    });
  }

  Future<void> _seekVerticalProgress(
    double value,
    NovelReaderViewState viewState,
    NovelReaderController controller,
  ) async {
    final session = _verticalSession.session;
    if (session == null ||
        !_isCurrentVerticalSession(session) ||
        session.surfaceIdentity != _readerSurfaceIdentity(viewState) ||
        !_scrollController.hasClients ||
        _isProgressSeekInFlight) {
      if (mounted) {
        setState(() => _progressSliderPreview = null);
      }
      return;
    }
    final fraction = value.clamp(0.0, 1.0).toDouble();
    final maxScrollExtent = _scrollController.position.maxScrollExtent;
    final geometry = _currentBodyGeometry(viewState);
    if (geometry == null || !geometry.isUsable || !_isReadingVisible) return;
    final targetOffset = (geometry.bodyTop + fraction * geometry.bodyRange)
        .clamp(0.0, maxScrollExtent)
        .toDouble();
    _progressDiagnostics.log(
      'slider_seek',
      fields: <String, Object?>{
        'novelId': widget.novelId,
        'episodeId': viewState.currentEpisode.episodeId,
        'targetPercent': fraction.toStringAsFixed(4),
        'targetOffset': targetOffset.toStringAsFixed(2),
        'maxScrollExtent': maxScrollExtent.toStringAsFixed(2),
      },
    );
    final request = _verticalSeekRequest = Object();
    _verticalTapTurn.retire();
    setState(() {
      _isProgressSeekInFlight = true;
      _progressSliderPreview = fraction;
    });
    _isProgrammaticScrollChange = true;
    try {
      _scrollController.jumpTo(targetOffset);
      final snapshot = _visibleBodySnapshot(viewState);
      await controller.onScrollOffsetChanged(
        targetOffset,
        bodySnapshot: snapshot,
      );
      if (snapshot != null) await controller.saveCurrentProgressNow(snapshot);
    } finally {
      if (identical(_verticalSeekRequest, request)) {
        _verticalSeekRequest = null;
        _isProgrammaticScrollChange = false;
        if (mounted) {
          setState(() {
            _isProgressSeekInFlight = false;
            _progressSliderPreview = null;
          });
          _observeReadingSurface();
        }
      }
    }
  }

  void _seekPagedProgress(double value, NovelReaderViewState viewState) {
    final position = _pagedPosition;
    if (_isProgressSeekInFlight ||
        position == null ||
        !position.isPageCountFinal ||
        position.episodeId != viewState.currentEpisode.episodeId) {
      if (mounted) {
        setState(() => _progressSliderPreview = null);
      }
      return;
    }
    final targetIndex = value.round().clamp(0, position.pageCount - 1).toInt();
    setState(() {
      _isProgressSeekInFlight = true;
      _progressSliderPreview = targetIndex.toDouble();
      _pendingPageSeekRequest = NovelReaderPageSeekRequest(
        requestId: ++_pageSeekSerial,
        episodeId: position.episodeId,
        paginationKey: position.paginationKey,
        pageIndex: targetIndex,
      );
    });
  }

  void _bindPaginationCacheSession(NovelReaderController controller) {
    if (_paginationSessionController == null) {
      _paginationSessionController = controller;
    } else if (!identical(_paginationSessionController, controller)) {
      _conversionPosition = null;
      _paginationSessionCache.dispose();
      _paginationSessionCache = NovelReaderPaginationSessionCache();
      _paginationSessionController = controller;
    }
  }

  Widget _buildReaderList(
    NovelReaderViewState viewState,
    NovelReaderTypography typography,
    ForumHtmlThemeContext htmlTheme,
    String imageReferer,
    ForumWebViewExternalLauncher externalLauncher, {
    required String surfaceIdentity,
    required double contentTopInset,
    required double contentBottomInset,
  }) {
    final lineHeight =
        (typography.body.fontSize ?? 14) * (typography.body.height ?? 1.5);
    if (lineHeight != _verticalLineHeight) {
      _verticalLineHeight = lineHeight;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _publishVerticalPageMetrics();
      });
    }
    if (viewState.preferences.flowMode != NovelReaderFlowMode.vertical) {
      return NovelReaderHtmlPagedSurface(
        readingAuthorityIdentity: viewState.readingAuthorityRevision,
        preparationService: ref.watch(
          novelReaderHtmlPreparationServiceProvider,
        ),
        paginationCache: _paginationSessionCache.paginationCache,
        paginationMeasureCache: _paginationSessionCache.measureCache,
        paginationBoundaryCache: _paginationSessionCache.boundaryCache,
        preparedChapterCache: _preparedChapterCache,
        rawHtml: viewState.currentContent.rawHtml,
        episode: viewState.currentEpisode,
        preferences: viewState.renderPreferences,
        typography: typography,
        theme: htmlTheme,
        imageReferer: _imageRefererFor(viewState),
        progressSnapshot: viewState.progressSnapshot,
        startsAtBeginning: ref
            .read(novelReaderControllerProvider(_args).notifier)
            .startsPagedAtBeginning,
        chromeInsets: ReaderChromeInsets(
          top: contentTopInset,
          bottom: contentBottomInset,
        ),
        semanticDocument: viewState.document,
        conversionPosition: _conversionPosition,
        onConversionPositionChanged: (position) {
          if (_isCurrentReaderSurface(surfaceIdentity)) {
            _conversionPosition = position;
          }
        },
        pageSeekRequest: _pendingPageSeekRequest,
        navigationController: _pagedNavigationController,
        chapterEntryRequest: _pendingChapterEntryRequest,
        onChapterEntryApplied: (request) {
          if (_isCurrentReaderSurface(surfaceIdentity)) {
            _retireChapterEntryRequest(requestId: request.requestId);
          }
        },
        previousChapterTitle: viewState.previousEpisode?.episodeTitle,
        nextChapterTitle: viewState.nextEpisode?.episodeTitle,
        onTurnToAdjacentChapter: (edge) {
          if (!_isCurrentReaderSurface(surfaceIdentity)) {
            return false;
          }
          return _turnToAdjacentChapter(edge, viewState);
        },
        onBeforeEInkPageJump: (forward) =>
            _triggerEInkPageRipple(forward: forward),
        onContentReady: () => _markReaderSurfaceReady(surfaceIdentity),
        onContentTerminal: () => _markReaderSurfaceReady(surfaceIdentity),
        onLinkTap: (link) {
          if (_isCurrentReaderSurface(surfaceIdentity)) {
            _openReaderLink(link, externalLauncher);
          }
        },
        onOpenImage: (request) {
          if (_isCurrentReaderSurface(surfaceIdentity)) {
            _openHtmlReaderImage(request);
          }
        },
        onImageFallback: (request) {
          if (_isCurrentReaderSurface(surfaceIdentity)) {
            _copyNovelImageUrl(request.url);
          }
        },
        onContentInteraction: _cancelPendingReaderTap,
        onChooseScrollMode: () {
          if (_isCurrentReaderSurface(surfaceIdentity)) {
            _chooseScrollMode(
              ref.read(novelReaderControllerProvider(_args).notifier),
            );
          }
        },
        onPositionChanged: (position) {
          if (!_isCurrentReaderSurface(surfaceIdentity)) {
            return;
          }
          setState(() {
            _pagedPosition = position;
            final pending = _pendingPageSeekRequest;
            if (pending != null &&
                pending.episodeId == position.episodeId &&
                pending.paginationKey == position.paginationKey &&
                pending.pageIndex == position.pageIndex) {
              _pendingPageSeekRequest = null;
              _progressSliderPreview = null;
              _isProgressSeekInFlight = false;
            }
          });
          _overlayController.hideMenu();
          _publishPagedPosition();
          _observeReadingSurface();
        },
        onImagesReadyChanged: (ready) {
          if (_isCurrentReaderSurface(surfaceIdentity)) {
            _imagesReady = ready;
            _publishPagedPosition();
            _observeReadingSurface();
          }
        },
        onScrollActivityChanged: (scrolling) {
          if (_isCurrentReaderSurface(surfaceIdentity)) {
            _readingScrolling = scrolling;
            _observeReadingSurface();
          }
        },
        onNavigationUnavailable: (_) {
          if (_isCurrentReaderSurface(surfaceIdentity)) {
            _showReaderSnackBar(
              AppLocalizations.of(context).novelPositionChanged,
            );
          }
        },
      );
    }
    final session = _verticalSession.bind(
      surfaceIdentity: surfaceIdentity,
      episodeId: viewState.currentEpisode.episodeId,
      isTransitioning: viewState.transition != null,
    );
    final themeRequest = _verticalSession.trackTheme(
      session,
      htmlTheme.signature,
      visibleOffset: _scrollController.hasClients
          ? _scrollController.offset
          : null,
    );
    return Padding(
      padding: EdgeInsets.only(
        top: contentTopInset,
        bottom: contentBottomInset,
      ),
      child: LayoutBuilder(
        builder: (context, readerConstraints) {
          final children = <Widget>[
            NovelReadingBodySliver(
              effectiveViewportHeight: math.max(0, readerConstraints.maxHeight),
              layoutIdentity: (surfaceIdentity, _bodyContentRevision),
              onGeometry: (geometry) {
                if (_isCurrentReaderSurface(surfaceIdentity)) {
                  _bodyGeometry = geometry;
                  _bodyGeometryOwner = surfaceIdentity;
                  _publishVerticalPageMetrics();
                  _scheduleVerticalRestoreAttempt(
                    session: session,
                    trigger: 'body_geometry',
                  );
                  _observeReadingSurface();
                }
              },
              sliver: NovelReaderHtmlDocumentView(
                preparationService: ref.watch(
                  novelReaderHtmlPreparationServiceProvider,
                ),
                asSliver: true,
                preparedChapterCache: _preparedChapterCache,
                rawHtml: viewState.currentContent.rawHtml,
                episode: viewState.currentEpisode,
                preferences: viewState.renderPreferences,
                typography: typography,
                theme: htmlTheme,
                imageReferer: _imageRefererFor(viewState),
                onLinkTap: (link) {
                  if (_isCurrentReaderSurface(surfaceIdentity)) {
                    _openReaderLink(link, externalLauncher);
                  }
                },
                onOpenImage: (request) {
                  if (_isCurrentReaderSurface(surfaceIdentity)) {
                    _openHtmlReaderImage(request);
                  }
                },
                onImageFallback: (request) {
                  if (_isCurrentReaderSurface(surfaceIdentity)) {
                    _copyNovelImageUrl(request.url);
                  }
                },
                onContentInteraction: _cancelPendingReaderTap,
                onImagesReadyChanged: (ready) {
                  if (_isCurrentReaderSurface(surfaceIdentity)) {
                    _imagesReady = ready;
                    _observeReadingSurface();
                  }
                },
                onContentReady: () {
                  if (_isSuspendedVerticalContent(session)) {
                    _verticalSession.markSuspendedContent(session);
                    return;
                  }
                  _restoreVerticalOffsetAfterThemeUpdate(request: themeRequest);
                  _restoreVerticalOffsetAfterContentReady(session: session);
                },
                onContentTerminal: () {
                  if (_isSuspendedVerticalContent(session)) {
                    _verticalSession.markSuspendedContent(
                      session,
                      terminal: true,
                    );
                    return;
                  }
                  if (!_isCurrentVerticalSession(session) ||
                      !_verticalSession.ownsTheme(themeRequest)) {
                    return;
                  }
                  _verticalSession.clearThemeRestore(themeRequest);
                  _verticalSession.markContentTerminal(session);
                  _markReaderSurfaceReady(surfaceIdentity);
                },
                onRetry: () {
                  if (_isCurrentReaderSurface(surfaceIdentity)) {
                    ref.invalidate(novelReaderControllerProvider(_args));
                  }
                },
              ),
            ),
            if (viewState.nextEpisode != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: viewState.preferences.paragraphSpacing * 2,
                  ),
                  child: NovelReaderNextChapterTransition(
                    nextEpisode: viewState.nextEpisode!,
                    onPressed: () {
                      if (_isCurrentReaderSurface(surfaceIdentity)) {
                        _openDifferentEpisode(
                          () => ref
                              .read(
                                novelReaderControllerProvider(_args).notifier,
                              )
                              .goToNextEpisode(),
                        );
                      }
                    },
                  ),
                ),
              ),
          ];
          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth == 0 &&
                  _isCurrentVerticalSession(session)) {
                if (notification is ScrollStartNotification) {
                  _readingScrolling = true;
                  _userScrollActive = notification.dragDetails != null;
                  if (notification.dragDetails != null) {
                    // A real drag takes over from a tap animation and retires any
                    // queued tap intent.
                    _verticalTapTurn.retire();
                  }
                  _observeReadingSurface();
                }
                if (notification is ScrollEndNotification) {
                  _readingScrolling = false;
                  _userScrollActive = false;
                  _observeReadingSurface();
                }
              }
              if (notification.depth == 0 &&
                  notification is ScrollStartNotification &&
                  notification.dragDetails != null &&
                  _isCurrentVerticalSession(session) &&
                  !_hasRestoredOffset) {
                _verticalSession.claimPosition(session);
                _scrollController.cancelRestore();
                _progressDiagnostics.log(
                  'restore_cancel',
                  fields: <String, Object?>{
                    'novelId': widget.novelId,
                    'episodeId': viewState.currentEpisode.episodeId,
                    'reason': 'user_scroll_started',
                  },
                );
              }
              return false;
            },
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (notification) {
                if (notification.depth == 0) {
                  _scheduleVerticalRestoreAttempt(
                    session: session,
                    trigger: 'metrics_changed',
                  );
                  _scheduleVerticalDockUpdate(surfaceIdentity);
                  _publishVerticalPageMetrics();
                }
                return false;
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final sidePadding = math.max(
                    viewState.preferences.pagePadding,
                    (constraints.maxWidth - _safeContentMaxWidth(typography)) /
                        2,
                  );
                  return CustomScrollView(
                    key: const Key('novel-reader-paragraph-list'),
                    controller: _scrollController,
                    slivers: [
                      SliverPadding(
                        key: const Key('novel-reader-content-column'),
                        padding: EdgeInsets.fromLTRB(
                          sidePadding,
                          viewState.preferences.pagePadding,
                          sidePadding,
                          viewState.preferences.pagePadding,
                        ),
                        sliver: SliverMainAxisGroup(slivers: children),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChapterInteractionsDock(
    BuildContext context,
    NovelReaderViewState viewState,
  ) {
    final preferences = ref
        .watch(novelChapterInteractionsDockControllerProvider)
        .value;
    final identity = _readerSurfaceIdentity(viewState);
    final l10n = AppLocalizations.of(context);
    final dockPalette = ThreadDetailNativePalette.resolve(Theme.of(context));
    final isPaged =
        viewState.preferences.flowMode != NovelReaderFlowMode.vertical;
    // The dock location already respects the system safe area; the clearance
    // covers the footer's remaining height and the gesture region. E-ink uses
    // the fixed 24dp footer so the dock never lands underneath it.
    final bottomClearance =
        ReaderReadingStatusBarLayout.dockClearanceForVariant(
          context,
          _readingStatusBarVariant,
        );
    return Padding(
      padding: EdgeInsets.only(bottom: bottomClearance),
      child: AnimatedBuilder(
        animation: Listenable.merge([_overlayController, _verticalDockVisible]),
        builder: (context, _) {
          final position = _pagedPosition;
          final atChapterEnd = isPaged
              ? position != null &&
                    position.episodeId == viewState.currentEpisode.episodeId &&
                    position.isPageCountFinal &&
                    position.pageIndex == position.pageCount - 1
              : _verticalDockIdentity == identity && _verticalDockVisible.value;
          final visible =
              preferences?.enabled == true &&
              _chapterInteractionsTarget(viewState) != null &&
              viewState.transition == null &&
              _readyReaderSurfaceIdentity == identity &&
              !_overlayController.isMenuVisible &&
              atChapterEnd;
          final busy = _chapterInteractionsPendingOwner == identity;
          return ReaderCornerDock(
            side: preferences?.side,
            visible: visible,
            onSideChanged: (side) => ref
                .read(novelChapterInteractionsDockControllerProvider.notifier)
                .setSide(side),
            dragHint: l10n.threadQuickScrollDragHint,
            moveLeftLabel: l10n.threadQuickScrollMoveLeft,
            moveRightLabel: l10n.threadQuickScrollMoveRight,
            saveFailedLabel: l10n.threadQuickScrollPositionSaveFailed,
            child: NovelReaderChapterInteractionsButton(
              visible: visible,
              busy: busy,
              onPointerDown: _cancelPendingReaderTap,
              onPressed: () => _openChapterInteractions(identity),
              backgroundColor: dockPalette.cardElevated,
              foregroundColor: dockPalette.title,
            ),
            feedbackBuilder: (elevation) =>
                NovelReaderChapterInteractionsButton(
                  surfaceKey: const Key(
                    'novel-reader-chapter-interactions-drag-feedback',
                  ),
                  visible: visible,
                  busy: busy,
                  onPressed: () => _openChapterInteractions(identity),
                  backgroundColor: dockPalette.cardElevated,
                  foregroundColor: dockPalette.title,
                  elevation: elevation,
                ),
          );
        },
      ),
    );
  }

  void _scheduleVerticalDockUpdate(String identity) {
    _pendingVerticalDockIdentity = identity;
    if (_verticalDockUpdateScheduled) return;
    _verticalDockUpdateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _verticalDockUpdateScheduled = false;
      if (!mounted) return;
      final requested = _pendingVerticalDockIdentity;
      final current = ref
          .read(novelReaderControllerProvider(_args))
          .asData
          ?.value;
      final valid =
          requested != null &&
          current != null &&
          current.preferences.flowMode == NovelReaderFlowMode.vertical &&
          _readerSurfaceIdentity(current) == requested &&
          _readyReaderSurfaceIdentity == requested &&
          _hasRestoredOffset &&
          _scrollController.hasClients &&
          _scrollController.position.hasContentDimensions;
      _verticalDockIdentity = valid ? requested : null;
      final metrics = valid ? _scrollController.position : null;
      final nearEnd =
          metrics != null &&
          metrics.extentAfter <= metrics.viewportDimension * 0.75;
      if (_verticalDockVisible.value != nearEnd) {
        _verticalDockVisible.value = nearEnd;
      }
    });
  }

  void _onScroll() {
    final session = _verticalSession.session;
    if (session == null ||
        !_isCurrentVerticalSession(session) ||
        !_scrollController.hasClients ||
        !_isReadingVisible) {
      return;
    }
    _scheduleVerticalDockUpdate(session.surfaceIdentity);
    _publishVerticalPageMetrics();
    _observeReadingSurface();
    if (_isProgrammaticScrollChange) {
      return;
    }
    if (_verticalSession.hasPendingThemeRestore) {
      return;
    }
    if (!_hasRestoredOffset) {
      // Ignore layout-driven position notifications until either restoration
      // succeeds or a real drag explicitly takes ownership of the position.
      return;
    }
    _overlayController.hideMenu();
    // Only drag/seek callbacks confirm navigation. Layout-driven offset changes
    // may update the view but must not create a new recorded visit.
    if (_userScrollActive) {
      final viewState = ref
          .read(novelReaderControllerProvider(_args))
          .asData
          ?.value;
      if (viewState != null) {
        ref
            .read(novelReaderControllerProvider(_args).notifier)
            .onScrollOffsetChanged(
              _scrollController.offset,
              maxScrollExtent: _scrollController.position.maxScrollExtent,
              bodySnapshot: _visibleBodySnapshot(viewState),
            );
      }
    }
  }

  NovelReadingBodyGeometry? _currentBodyGeometry(
    NovelReaderViewState viewState,
  ) {
    final geometry = _bodyGeometry;
    if (geometry == null ||
        _bodyGeometryOwner != _readerSurfaceIdentity(viewState) ||
        !_scrollController.hasClients) {
      return null;
    }
    // The scroll viewport is the readable window itself: the top safe area and
    // the persistent footer live outside it, so the offset is already the
    // content coordinate at the top of the window.
    final viewportTop = _scrollController.offset;
    final viewportHeight = math.max(
      0.0,
      _scrollController.position.viewportDimension,
    );
    final visible = math.max(
      0.0,
      math.min(
            geometry.bodyTop + geometry.bodyHeight,
            viewportTop + viewportHeight,
          ) -
          math.max(geometry.bodyTop, viewportTop),
    );
    return NovelReadingBodyGeometry(
      bodyTop: geometry.bodyTop,
      bodyHeight: geometry.bodyHeight,
      viewportTop: viewportTop,
      effectiveViewportHeight: viewportHeight,
      visibleBodyExtent: visible,
      finalBoundaryKnown: geometry.finalBoundaryKnown,
    );
  }

  NovelReaderProgressSnapshot? _visibleBodySnapshot(
    NovelReaderViewState viewState,
  ) {
    final geometry = _currentBodyGeometry(viewState);
    if (geometry == null) return null;
    final percent = geometry.progressPercent;
    return _progressPolicy
        .verticalSnapshot(
          novelId: widget.novelId,
          episodeId: viewState.currentEpisode.episodeId,
          scrollOffset: _scrollController.offset,
        )
        .copyWith(
          progressPercent: percent ?? 0,
          isProgressPercentValid: percent != null,
          percentBasis: NovelProgressPercentBasis.bodyGeometryV1,
        );
  }

  void _observeReadingSurface() {
    if (!mounted) return;
    if (!_isReadingVisible) {
      ref
          .read(novelReaderControllerProvider(_args).notifier)
          .cancelPendingCompletion();
      return;
    }
    // Route dependencies and layout can change during build. Publish facts
    // after layout rather than mutating Riverpod state from a build callback.
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks) {
      if (!_readingObservationScheduled) {
        _readingObservationScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _readingObservationScheduled = false;
          if (mounted) _observeReadingSurface();
        });
      }
      return;
    }
    final viewState = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    if (viewState == null) return;
    final controller = ref.read(novelReaderControllerProvider(_args).notifier);
    final identity = _readerSurfaceIdentity(viewState);
    final vertical =
        viewState.preferences.flowMode == NovelReaderFlowMode.vertical;
    final geometry = vertical ? _currentBodyGeometry(viewState) : null;
    final position = _pagedPosition;
    controller.observeReadingSurface(
      bodyReady:
          _imagesReady &&
          _readyReaderSurfaceIdentity == identity &&
          (vertical ? _verticalSession.contentReady : position != null),
      restoreSettled: vertical ? _hasRestoredOffset : position != null,
      finalBoundaryKnown: vertical
          ? geometry?.finalBoundaryKnown == true
          : position?.isPageCountFinal == true,
      atBodyEnd: vertical
          ? geometry?.atBodyEnd == true
          : position != null &&
                position.pageIndex == position.pageCount - 1 &&
                position.isBodyEndVisible,
      wholeBodyVisible: vertical
          ? geometry?.wholeBodyVisible == true
          : position?.pageCount == 1 && position?.isWholeBodyVisible == true,
      idle:
          !_readingScrolling &&
          !_isProgressSeekInFlight &&
          !_isProgrammaticScrollChange &&
          !_verticalSession.hasPendingThemeRestore,
      geometryIdentity: vertical
          ? geometry?.layoutIdentity
          : position == null
          ? null
          : (
              identity,
              position.paginationKey,
              position.pageCount,
              position.isPageCountFinal,
            ),
      bodySnapshot: vertical ? _visibleBodySnapshot(viewState) : null,
    );
  }

  void _publishPagedPosition() {
    if (!_isReadingVisible || !_imagesReady) return;
    final position = _pagedPosition;
    final viewState = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    if (position == null ||
        viewState == null ||
        _readyReaderSurfaceIdentity != _readerSurfaceIdentity(viewState)) {
      return;
    }
    ref
        .read(novelReaderControllerProvider(_args).notifier)
        .onPagedPositionChanged(position);
  }

  void _restoreVerticalOffsetAfterThemeUpdate({
    required NovelReaderVerticalThemeRequest request,
  }) {
    final offset = _verticalSession.themeRestoreOffset(request);
    if (!_isCurrentVerticalSession(request.session) ||
        offset == null ||
        !_scrollController.hasClients) {
      return;
    }
    final max = _scrollController.position.maxScrollExtent;
    final restoredOffset = offset.clamp(0.0, max).toDouble();
    _isProgrammaticScrollChange = true;
    try {
      _scrollController.jumpTo(restoredOffset);
    } finally {
      _isProgrammaticScrollChange = false;
      _verticalSession.clearThemeRestore(request);
    }
    if (!_isCurrentVerticalSession(request.session)) return;
    _observeReadingSurface();
  }

  void _restoreVerticalOffsetAfterContentReady({
    required NovelReaderVerticalSessionToken session,
  }) {
    if (!_isCurrentVerticalSession(session) ||
        !_verticalSession.markContentReady(session)) {
      _progressDiagnostics.log(
        'html_ready_stale',
        fields: <String, Object?>{
          'novelId': widget.novelId,
          'episodeId': session.episodeId,
          'callbackOwner': session.owner,
          'activeOwner': _verticalSession.session?.owner,
        },
      );
      return;
    }
    // Body-built can precede the renderer's final sliver layout. Discard the
    // loading/empty measurement and request a fresh sample for this content.
    _verticalTapTurn.retire();
    setState(() {
      _bodyContentRevision += 1;
      _bodyGeometry = null;
      _bodyGeometryOwner = null;
    });
    final current = ref
        .read(novelReaderControllerProvider(_args))
        .asData!
        .value;
    _progressDiagnostics.log(
      'html_ready',
      fields: <String, Object?>{
        'novelId': widget.novelId,
        'episodeId': session.episodeId,
        'owner': session.owner,
        'openPolicy': widget.openPolicy.name,
        'hasClients': _scrollController.hasClients,
        'snapshotOffset': current.progressSnapshot.scrollOffset.toStringAsFixed(
          2,
        ),
        'snapshotPercent': current.progressSnapshot.progressPercent
            .toStringAsFixed(4),
        'snapshotFlowMode': current.progressSnapshot.flowMode.name,
      },
    );
    if (_hasRestoredOffset) {
      _notifyVerticalContentReady(session);
      return;
    }
    if (_scrollController.hasClients) {
      // Content-ready is already post-frame; preserve immediate prepaint restore.
      _verticalSession.clearScheduledRestore(session);
      unawaited(
        _attemptVerticalRestore(session: session, trigger: 'html_ready'),
      );
      return;
    }
    _scheduleVerticalRestoreAttempt(session: session, trigger: 'html_ready');
  }

  void _scheduleVerticalRestoreAttempt({
    required NovelReaderVerticalSessionToken session,
    required String trigger,
  }) {
    if (!_isCurrentVerticalSession(session) ||
        !_verticalSession.contentReady ||
        _hasRestoredOffset) {
      return;
    }
    if (_verticalSession.hasScheduledRestore(session)) {
      WidgetsBinding.instance.scheduleFrame();
      return;
    }
    final request = _verticalSession.scheduleRestore(session);
    if (request == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_verticalSession.takeScheduledRestore(request)) return;
      unawaited(_attemptVerticalRestore(session: session, trigger: trigger));
    });
    // A post-frame callback does not itself request another frame.
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _attemptVerticalRestore({
    required NovelReaderVerticalSessionToken session,
    required String trigger,
  }) async {
    if (!_isCurrentVerticalSession(session)) return;
    final request = _verticalSession.beginRestore(session);
    if (request == null) return;
    final current = ref
        .read(novelReaderControllerProvider(_args))
        .asData!
        .value;
    final snapshot = current.progressSnapshot;
    final override = _verticalSession.restoreOffsetOverride;
    if (override == null &&
        snapshot.scrollOffset <= 0 &&
        snapshot.progressPercent <= 0 &&
        snapshot.paginationKey == null &&
        (!_scrollController.hasClients ||
            _scrollController.offset.abs() <= 0.5)) {
      _verticalSession.finishRestore(request, applied: true);
      _progressDiagnostics.log(
        'restore_beginning',
        fields: <String, Object?>{
          'novelId': widget.novelId,
          'episodeId': session.episodeId,
          'openPolicy': widget.openPolicy.name,
        },
      );
      _notifyVerticalContentReady(session);
      return;
    }
    if (!_scrollController.hasClients) {
      _verticalSession.finishRestore(request, applied: false);
      _logVerticalRestoreWait(
        episodeId: session.episodeId,
        trigger: trigger,
        snapshot: snapshot,
        reason: 'no_scroll_clients',
      );
      return;
    }
    final max = _scrollController.position.maxScrollExtent;
    final body = _currentBodyGeometry(current);
    final usesBodyBasis =
        snapshot.percentBasis == NovelProgressPercentBasis.bodyGeometryV1 ||
        snapshot.percentBasis == NovelProgressPercentBasis.pagedStartV1;
    if (override == null &&
        usesBodyBasis &&
        snapshot.isProgressPercentValid == true &&
        snapshot.progressPercent > 0 &&
        (body == null || !body.isUsable || body.bodyHeight <= 0)) {
      _verticalSession.finishRestore(request, applied: false);
      return;
    }
    final offset =
        override ??
        _progressPolicy.restoreScrollOffset(
          snapshot,
          maxScrollExtent: max,
          viewportDimension: _scrollController.position.viewportDimension,
          bodyTop: body?.bodyTop,
          bodyHeight: body?.bodyHeight,
          effectiveViewportHeight: body?.effectiveViewportHeight,
        );
    _progressDiagnostics.log(
      'restore_apply',
      fields: <String, Object?>{
        'novelId': widget.novelId,
        'episodeId': session.episodeId,
        'trigger': trigger,
        'openPolicy': widget.openPolicy.name,
        'snapshotFlowMode': snapshot.flowMode.name,
        'snapshotOffset': snapshot.scrollOffset.toStringAsFixed(2),
        'snapshotPercent': snapshot.progressPercent.toStringAsFixed(4),
        'maxScrollExtent': max.toStringAsFixed(2),
        'viewportDimension': _scrollController.position.viewportDimension
            .toStringAsFixed(2),
        'targetOffset': offset.toStringAsFixed(2),
      },
    );
    final restored = await _scrollController.restore((metrics) {
      // Do not cancel/mutate ScrollPosition from inside its layout resolver.
      if (!_isCurrentVerticalSession(session) ||
          !_verticalSession.ownsRestore(request)) {
        return metrics.pixels;
      }
      return override ??
          _progressPolicy.restoreScrollOffset(
            snapshot,
            maxScrollExtent: metrics.maxScrollExtent,
            viewportDimension: metrics.viewportDimension,
            bodyTop: body?.bodyTop,
            bodyHeight: body?.bodyHeight,
            effectiveViewportHeight: body?.effectiveViewportHeight,
          );
    });
    final applied =
        restored &&
        _isCurrentVerticalSession(session) &&
        _scrollController.hasClients;
    if (!_verticalSession.finishRestore(request, applied: applied)) return;
    _notifyVerticalContentReady(session);
    _observeReadingSurface();
  }

  void _logVerticalRestoreWait({
    required String episodeId,
    required String trigger,
    required NovelReaderProgressSnapshot snapshot,
    required String reason,
    double? maxScrollExtent,
  }) {
    _progressDiagnostics.log(
      'restore_wait',
      fields: <String, Object?>{
        'novelId': widget.novelId,
        'episodeId': episodeId,
        'trigger': trigger,
        'reason': reason,
        'snapshotOffset': snapshot.scrollOffset.toStringAsFixed(2),
        'snapshotPercent': snapshot.progressPercent.toStringAsFixed(4),
        'maxScrollExtent': maxScrollExtent?.toStringAsFixed(2),
      },
    );
  }

  void _notifyVerticalContentReady(NovelReaderVerticalSessionToken session) {
    if (!_isCurrentVerticalSession(session)) return;
    _markReaderSurfaceReady(session.surfaceIdentity);
    if (!_isReadingVisible) return;
    unawaited(
      ref
          .read(novelReaderControllerProvider(_args).notifier)
          .onVerticalContentReady(
            session.episodeId,
            bodySnapshot: _imagesReady
                ? _visibleBodySnapshot(
                    ref
                        .read(novelReaderControllerProvider(_args))
                        .asData!
                        .value,
                  )
                : null,
          ),
    );
  }

  Future<void> _popReader() async {
    await _flushProgressAndPop();
  }

  Future<void> _flushProgressAndPop() async {
    if (_isHandlingPop) {
      return;
    }
    _isHandlingPop = true;
    try {
      await _saveVisibleProgressNow(reason: 'route_pop');
      if (!mounted) {
        return;
      }
      _allowPopAfterProgressFlush = true;
      Navigator.of(context).pop();
    } finally {
      _isHandlingPop = false;
    }
  }

  /// Handles a page turn that ran past either end of the chapter.
  ///
  /// Forward lands on the next chapter's first page, which is the transition
  /// default. Backward has to land on the previous chapter's *last* page, so it
  /// arms an entry request that the paged surface resolves once that chapter's
  /// plan is complete and its page count is known.
  /// Returns whether the turn was accepted. The answer has to be synchronous:
  /// the paged surface locks its gesture on the strength of it, and a decline
  /// arms no entry request and therefore produces nothing that would unlock it.
  bool _turnToAdjacentChapter(
    NovelReaderChapterEdge edge,
    NovelReaderViewState viewState,
  ) {
    if (viewState.transition != null) {
      return false;
    }
    final target = edge == NovelReaderChapterEdge.end
        ? viewState.nextEpisode
        : viewState.previousEpisode;
    if (target == null) {
      return false;
    }
    final controller = ref.read(novelReaderControllerProvider(_args).notifier);
    final identity = _readerSurfaceIdentity(viewState);
    final confirmEnd =
        edge == NovelReaderChapterEdge.end &&
        _isReadingVisible &&
        _imagesReady &&
        _readyReaderSurfaceIdentity == identity;
    unawaited(
      _runChapterTurn(
        edge,
        controller,
        target.episodeId,
        confirmEnd: confirmEnd,
      ),
    );
    return true;
  }

  Future<void> _runChapterTurn(
    NovelReaderChapterEdge edge,
    NovelReaderController controller,
    String targetEpisodeId, {
    required bool confirmEnd,
  }) async {
    final sourceArgs = _args;
    final current = ref
        .read(novelReaderControllerProvider(sourceArgs))
        .asData
        ?.value;
    if (current == null) return;
    final identity = _readerSurfaceIdentity(current);
    bool ownsSource() =>
        mounted &&
        _isReadingVisible &&
        _args == sourceArgs &&
        identical(
          ref.read(novelReaderControllerProvider(sourceArgs).notifier),
          controller,
        ) &&
        _isCurrentReaderSurface(identity) &&
        ref
                .read(novelReaderControllerProvider(sourceArgs))
                .asData
                ?.value
                .readingAuthorityRevision ==
            current.readingAuthorityRevision;
    var targetArmed = false;
    try {
      if (confirmEnd) {
        try {
          await controller.settleCurrentCompletionWrite();
        } catch (_) {
          if (mounted && ownsSource()) {
            _showReaderSnackBar(
              AppLocalizations.of(context).novelSaveReadingProgressFailed,
            );
          }
          return;
        }
        if (!ownsSource()) return;
        if (_imagesReady &&
            _readyReaderSurfaceIdentity == identity &&
            _pagedNavigationController.confirmChapterEndNavigation()) {
          _observeReadingSurface();
          if (!await controller.waitForPendingChapterCompletion()) return;
        }
      }
      if (!ownsSource()) return;
      // Arm the next chapter only after the source confirmation. Changing this
      // request earlier would retire the paged surface's navigation evidence.
      setState(() {
        _pendingChapterEntryRequest = NovelReaderChapterEntryRequest(
          requestId: ++_chapterEntrySerial,
          episodeId: targetEpisodeId,
          edge: edge == NovelReaderChapterEdge.end
              ? NovelReaderChapterEdge.start
              : NovelReaderChapterEdge.end,
        );
      });
      targetArmed = true;
      final entryRequestId = _pendingChapterEntryRequest?.requestId;
      final didSucceed = await _openDifferentEpisode(
        edge == NovelReaderChapterEdge.end
            ? controller.goToNextEpisode
            : controller.goToPreviousEpisode,
      );
      if (!didSucceed && entryRequestId != null) {
        _retireChapterEntryRequest(requestId: entryRequestId);
      }
    } finally {
      if (!targetArmed && mounted && _isCurrentReaderSurface(identity)) {
        _pagedNavigationController.cancelChapterTurn();
      }
    }
  }

  /// Retires the armed entry request, which is what re-arms the turn gesture.
  /// Guarded by [requestId] so a stale completion cannot cancel a newer turn.
  void _retireChapterEntryRequest({int? requestId}) {
    if (!mounted) {
      return;
    }
    final request = _pendingChapterEntryRequest;
    if (request == null) {
      return;
    }
    if (requestId != null && request.requestId != requestId) {
      return;
    }
    setState(() => _pendingChapterEntryRequest = null);
  }

  Future<bool> _openDifferentEpisode(Future<bool> Function() action) async {
    final sourceArgs = _args;
    final provider = novelReaderControllerProvider(sourceArgs);
    final state = ref.read(provider);
    final current = state.asData?.value;
    if (state.isLoading || current == null || current.transition != null) {
      return false;
    }
    final sourceController = ref.read(provider.notifier);
    final identity = _readerSurfaceIdentity(current);
    final surfaceWasReady = _readyReaderSurfaceIdentity == identity;
    final request = _verticalSession.beginChapterTransition(
      surfaceIdentity: identity,
      episodeId: current.currentEpisode.episodeId,
      visibleOffset:
          current.preferences.flowMode == NovelReaderFlowMode.vertical &&
              _hasRestoredOffset &&
              _scrollController.hasClients
          ? _scrollController.offset
          : null,
    );
    bool ownsSource() =>
        mounted &&
        _args == sourceArgs &&
        _verticalSession.ownsChapterTransition(request) &&
        identical(ref.read(provider.notifier), sourceController) &&
        _isCurrentReaderSurface(identity);
    try {
      await _saveVisibleProgressNow(reason: 'before_episode_switch');
    } catch (_) {
      if (mounted && ownsSource()) {
        _showReaderSnackBar(
          AppLocalizations.of(context).novelSaveReadingProgressFailed,
        );
      }
      _verticalSession.finishChapterTransition(request);
      return false;
    }
    if (!ownsSource()) {
      _verticalSession.finishChapterTransition(request);
      return false;
    }
    _suspendVerticalSurface(preserveReady: true);
    if (_scrollController.hasClients) {
      _isProgrammaticScrollChange = true;
      try {
        _scrollController.jumpTo(0);
      } finally {
        _isProgrammaticScrollChange = false;
      }
    }
    _overlayController.hideMenu();
    final didSucceed = await action();
    if (!mounted ||
        _args != sourceArgs ||
        !_verticalSession.ownsChapterTransition(request)) {
      return didSucceed;
    }
    final sourceStillCurrent = _isCurrentReaderSurface(identity);
    if (sourceStillCurrent) {
      // A failed switch keeps the same HTML widget, which may never emit ready again.
      final recovered = _verticalSession.recoverChapterTransition(request);
      if (recovered != null &&
          current.preferences.flowMode == NovelReaderFlowMode.vertical &&
          _verticalSession.contentReady) {
        _scheduleVerticalRestoreAttempt(
          session: recovered,
          trigger: 'chapter_switch_failed',
        );
      } else if (surfaceWasReady) {
        _markReaderSurfaceReady(identity);
      }
    }
    _verticalSession.finishChapterTransition(request);
    if (!didSucceed && sourceStillCurrent) {
      _showReaderSnackBar(
        AppLocalizations.of(context).novelChapterSwitchFailed,
      );
    }
    return didSucceed;
  }

  Future<void> _saveVisibleProgressNow({required String reason}) async {
    final state = ref.read(novelReaderControllerProvider(_args));
    final viewState = state.isLoading ? null : state.asData?.value;
    if (viewState == null) {
      _progressDiagnostics.log(
        'visible_flush_skip',
        fields: <String, Object?>{
          'novelId': widget.novelId,
          'reason': reason,
          'cause': 'state_unavailable',
        },
      );
      return;
    }
    final controller = ref.read(novelReaderControllerProvider(_args).notifier);
    if (viewState.preferences.flowMode != NovelReaderFlowMode.vertical) {
      _logVisibleFlush(reason: reason, snapshot: viewState.progressSnapshot);
      await controller.saveCurrentProgressNow(viewState.progressSnapshot);
      return;
    }
    if (!_scrollController.hasClients || !_hasRestoredOffset) {
      _logVisibleFlush(
        reason: reason,
        snapshot: viewState.progressSnapshot,
        hasClients: _scrollController.hasClients,
        hasRestoredOffset: _hasRestoredOffset,
      );
      await controller.saveCurrentProgressNow(viewState.progressSnapshot);
      return;
    }
    final maxScrollExtent = _scrollController.position.maxScrollExtent;
    final snapshot =
        _visibleBodySnapshot(viewState) ?? viewState.progressSnapshot;
    _logVisibleFlush(
      reason: reason,
      snapshot: snapshot,
      maxScrollExtent: maxScrollExtent,
      hasClients: true,
      hasRestoredOffset: _hasRestoredOffset,
    );
    await controller.saveCurrentProgressNow(snapshot);
  }

  void _logVisibleFlush({
    required String reason,
    required NovelReaderProgressSnapshot snapshot,
    double? maxScrollExtent,
    bool? hasClients,
    bool? hasRestoredOffset,
  }) {
    _progressDiagnostics.log(
      'visible_flush',
      fields: <String, Object?>{
        'reason': reason,
        'novelId': snapshot.novelId,
        'episodeId': snapshot.episodeId,
        'flowMode': snapshot.flowMode.name,
        'scrollOffset': snapshot.scrollOffset.toStringAsFixed(2),
        'progressPercent': snapshot.progressPercent.toStringAsFixed(4),
        'pageIndex': snapshot.pageIndex,
        'pageCount': snapshot.pageCount,
        'maxScrollExtent': maxScrollExtent?.toStringAsFixed(2),
        'hasClients': hasClients,
        'hasRestoredOffset': hasRestoredOffset,
      },
    );
  }

  // Only an explicit user choice changes and persists the reading mode.
  Future<void> _chooseScrollMode(NovelReaderController controller) async {
    final state = ref.read(novelReaderControllerProvider(_args));
    if (state.isLoading) return;
    final current = state.value;
    if (current == null ||
        current.preferences.flowMode == NovelReaderFlowMode.vertical) {
      return;
    }
    final next = current.persistedPreferences.copyWith(
      flowMode: NovelReaderFlowMode.vertical,
    );
    final coordinator = _displayPreferencesCoordinatorFor(controller);
    coordinator.begin(
      preferences: current.preferences,
      persistedPreferences: current.persistedPreferences,
    );
    await coordinator.commitImmediately(
      next,
      onFailure: () {
        if (!mounted) return;
        _showReaderSnackBar(
          AppLocalizations.of(context).novelReturnToScrollFailed,
        );
      },
    );
  }

  Future<T> _runWithReaderSemanticsSuspended<T>(
    Future<T> Function() action,
  ) async {
    await _saveVisibleProgressNow(reason: 'reader_overlay');
    _suspendReaderSemantics();
    try {
      return await action();
    } finally {
      _resumeReaderSemantics();
    }
  }

  Future<void> _runWithSourceReadingSuspended(
    Future<void> Function() action,
  ) async {
    final args = _args;
    final provider = novelReaderControllerProvider(args);
    final controller = ref.read(provider.notifier);
    final current = ref.read(provider).asData?.value;
    if (current == null) return;
    final identity = _readerSurfaceIdentity(current);
    try {
      await _saveVisibleProgressNow(reason: 'before_source_reading');
    } catch (_) {
      if (mounted && _isCurrentReaderSurface(identity)) {
        _showReaderSnackBar(
          AppLocalizations.of(context).novelSaveReadingProgressFailed,
        );
      }
      return;
    }
    if (!mounted ||
        _args != args ||
        !identical(ref.read(provider.notifier), controller) ||
        !_isCurrentReaderSurface(identity)) {
      return;
    }
    final handoff = controller.beginSourceReadingHandoff();
    if (handoff == null) return;
    _suspendReaderSemantics();
    try {
      // Publish the covered semantics and retired navigation proof before a
      // native source route mounts its own HTML semantics tree.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      await action();
    } finally {
      try {
        if (mounted &&
            _args == args &&
            identical(ref.read(provider.notifier), controller)) {
          await controller.acceptSourceReadingReturn(handoff);
        }
      } catch (_) {
        // A failed refresh must leave the old producer retired, not overwrite
        // a source position using the stale snapshot during route exit.
        if (mounted) {
          _showReaderSnackBar(
            AppLocalizations.of(context).novelSaveReadingProgressFailed,
          );
        }
      } finally {
        _resumeReaderSemantics();
      }
    }
  }

  void _suspendReaderSemantics() {
    if (!mounted) {
      _readerSemanticsSuspendCount += 1;
      return;
    }
    setState(() {
      _readerSemanticsSuspendCount += 1;
    });
    _syncReadingVisibility();
  }

  void _resumeReaderSemantics() {
    if (_readerSemanticsSuspendCount == 0) {
      return;
    }
    if (!mounted) {
      _readerSemanticsSuspendCount -= 1;
      return;
    }
    setState(() {
      _readerSemanticsSuspendCount -= 1;
    });
    _syncReadingVisibility();
  }

  Future<void> _showChapterListSheet(
    NovelReaderViewState viewState,
    NovelReaderController controller,
  ) async {
    await controller.refreshReadingState();
    if (!mounted) {
      return;
    }
    final panelPalette = _panelPaletteFor(viewState);
    await _runWithReaderSemanticsSuspended(() async {
      final selected = await showAdaptivePanel<_NovelReaderCatalogSelection>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: panelPalette.panelSurface,
        builder: (context) => Consumer(
          builder: (context, ref, _) {
            final latest =
                ref.watch(novelReaderControllerProvider(_args)).value ??
                viewState;
            return NovelReaderChapterListSheet(
              viewState: latest,
              palette: panelPalette,
              onDeleteBookmark: controller.removeBookmark,
              onToggleReadState:
                  ref.read(novelReadingStateRepositoryProvider) == null
                  ? null
                  : (episodeId, isRead) async {
                      try {
                        await controller.setChapterRead(episodeId, isRead);
                      } catch (_) {
                        if (mounted) {
                          _showReaderSnackBar(
                            AppLocalizations.of(this.context)
                                .libraryDetailReadStateUpdateFailed,
                          );
                        }
                      }
                    },
            );
          },
        ),
      );
      if (selected == null ||
          (!selected.fromBeginning &&
              selected.episode.episodeId ==
                  viewState.currentEpisode.episodeId)) {
        return;
      }
      if (!mounted) {
        return;
      }
      await _openDifferentEpisode(
        () => selected.fromBeginning
            ? controller.openEpisodeFromBeginning(selected.episode.episodeId)
            : controller.openEpisodeFromCatalog(selected.episode.episodeId),
      );
    });
  }

  void _scheduleFontReferenceRepair(
    NovelReaderViewState viewState,
    NovelReaderController controller,
  ) {
    if (!identical(_fontRepairOwner, controller)) {
      _fontRepairOwner = controller;
      _fontRepairId = null;
    }
    final resolution = viewState.fontResolution;
    if (resolution.failure == null &&
        viewState.persistedPreferences.fontFamily == viewState.bodyFont.id) {
      _fontRepairId = null;
      return;
    }
    final unavailable =
        resolution.failure == FontLibraryFailure.notFound ||
        resolution.failure == FontLibraryFailure.invalidFont ||
        resolution.failure == FontLibraryFailure.unsupportedFormat;
    if (!unavailable ||
        viewState.persistedPreferences.fontFamily != resolution.requestedId ||
        _fontRepairId == resolution.requestedId) {
      return;
    }
    _fontRepairId = resolution.requestedId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !identical(
            ref.read(novelReaderControllerProvider(_args).notifier),
            controller,
          )) {
        return;
      }
      final latest = ref
          .read(novelReaderControllerProvider(_args))
          .asData
          ?.value;
      if (latest == null ||
          latest.fontResolution.failure == null ||
          latest.fontResolution.requestedId != resolution.requestedId ||
          latest.persistedPreferences.fontFamily != resolution.requestedId) {
        return;
      }
      // Repairs share the existing preference write barrier. A failed repair
      // is attempted once, so storage failure cannot produce a save/reflow loop.
      final coordinator = _displayPreferencesCoordinatorFor(controller);
      unawaited(
        coordinator.repairPersistedFontReference(
          () => controller.repairPersistedFontReference(
            resolution.requestedId,
            isCurrent: () =>
                mounted &&
                identical(
                  ref.read(novelReaderControllerProvider(_args).notifier),
                  controller,
                ),
          ),
        ),
      );
      _showReaderSnackBar(
        resolution.failure == FontLibraryFailure.notFound
            ? AppLocalizations.of(context).fontSelectorNotFound
            : AppLocalizations.of(context).fontSelectorInvalidFont,
      );
    });
  }

  ReaderPanelPalette _panelPaletteFor(NovelReaderViewState viewState) {
    final baseTheme = Theme.of(context);
    final palette = _themeResolver.resolve(
      preferences: viewState.preferences,
      theme: baseTheme,
      eInkMode: _eInkModeEnabled,
    );
    return ReaderPanelPalette.fromNovelPalette(
      brightness: palette.brightness,
      background: palette.background,
      surface: palette.surface,
      foreground: palette.controlForeground,
      muted: palette.controlMuted,
      accent: palette.accent,
      baseTheme: baseTheme,
    );
  }

  Future<void> _showDisplaySettingsSheet(
    NovelReaderViewState viewState,
    NovelReaderController controller,
  ) async {
    if (ref.read(novelReaderControllerProvider(_args)).isLoading) return;
    _overlayController.hideMenu();
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.5;
    final panelPalette = _panelPaletteFor(viewState);
    final coordinator = _displayPreferencesCoordinatorFor(controller);
    coordinator.begin(
      preferences: viewState.editablePreferences,
      persistedPreferences: viewState.persistedPreferences,
    );
    if (mounted) {
      setState(() => _displaySettingsOpen = true);
    }
    try {
      await _runWithReaderSemanticsSuspended(() async {
        await showAdaptivePanel<void>(
          context: context,
          backgroundColor: panelPalette.panelSurface,
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          builder: (context) => NovelReaderDisplaySettingsSheet(
            initialPreferences: viewState.editablePreferences,
            onPreferencesChanged: coordinator.change,
            onPreferencesCommitted: (_) => unawaited(coordinator.flush()),
            fontPreviewStyle: _typographyResolver
                .resolve(
                  preferences: viewState.preferences,
                  resolvedFont: viewState.bodyFont,
                  theme: Theme.of(this.context),
                  palette: _themeResolver.resolve(
                    preferences: viewState.preferences,
                    theme: Theme.of(this.context),
                    eInkMode: _eInkModeEnabled,
                  ),
                )
                .body,
          ),
        );
        if (!mounted) {
          return;
        }
        await coordinator.flush();
      });
    } finally {
      if (mounted) {
        setState(() => _displaySettingsOpen = false);
      }
    }
  }

  NovelReaderDisplayPreferencesCoordinator _displayPreferencesCoordinatorFor(
    NovelReaderController controller,
  ) {
    if (identical(_displayPreferencesOwner, controller)) {
      return _displayPreferencesCoordinator!;
    }
    _retireDisplayPreferencesCoordinator();
    _displayPreferencesOwner = controller;
    return _displayPreferencesCoordinator =
        NovelReaderDisplayPreferencesCoordinator(
          preview: controller.previewPreferences,
          commit: controller.commitPreferences,
          revertPreview: controller.revertPreferencePreview,
          precedingCommit: _displayCommitTail,
          onFailure: () {
            if (!mounted) return;
            _showReaderSnackBar(
              AppLocalizations.of(context).novelSaveDisplaySettingsFailed,
            );
          },
        );
  }

  void _retireDisplayPreferencesCoordinator() {
    final coordinator = _displayPreferencesCoordinator;
    if (coordinator != null) _displayCommitTail = coordinator.dispose();
    _displayPreferencesCoordinator = null;
    _displayPreferencesOwner = null;
  }

  Future<void> _toggleEpisodeBookmark(NovelReaderViewState viewState) async {
    final controller = ref.read(novelReaderControllerProvider(_args).notifier);
    await controller.toggleCurrentEpisodeBookmark();
    if (!mounted) {
      return;
    }
    final latest = ref.read(novelReaderControllerProvider(_args)).value;
    final isBookmarked =
        latest?.hasCurrentEpisodeBookmark ??
        !viewState.hasCurrentEpisodeBookmark;
    final l10n = AppLocalizations.of(context);
    _showReaderSnackBar(
      isBookmarked ? l10n.novelBookmarkAdded : l10n.novelBookmarkRemoved,
    );
  }

  Future<void> _openSourceThread(NovelReaderViewState viewState) async {
    final identity = _readerSurfaceIdentity(viewState);
    final episode = viewState.currentEpisode;
    final target = ThreadPostTarget(
      tid: episode.sourceTid,
      pid: episode.sourcePid ?? '',
    );
    await _runWithSourceReadingSuspended(() async {
      if (!_isCurrentReaderSurface(identity)) return;
      if (!target.isValid) {
        // A missing PID cannot prove which body belongs to this chapter.
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ThreadDetailPage(
              tid: episode.sourceTid,
              subject: _novelTitle(viewState),
            ),
          ),
        );
        return;
      }
      await launchNovelSourceThreadRoute(
        context: context,
        session: _postRouteSession,
        resolver: ref.read(threadPostRouteResolverProvider),
        target: target,
        isCurrent: () => _isCurrentReaderSurface(identity),
        readingContext: NovelSourceReadingContext(
          novelId: widget.novelId,
          initialEpisodeId: episode.episodeId,
          chapters: viewState.episodes.map(
            (chapter) => NovelSourceReadingChapter(
              episodeId: chapter.episodeId,
              sourceTid: chapter.sourceTid,
              sourcePid: chapter.sourcePid,
            ),
          ),
        ),
        createAdapter: ref.read(novelSourceReadingAdapterFactoryProvider),
        subject: _novelTitle(viewState),
      );
    });
  }

  ThreadPostTarget? _chapterInteractionsTarget(NovelReaderViewState viewState) {
    final target = ThreadPostTarget(
      tid: viewState.currentEpisode.sourceTid,
      pid: viewState.currentEpisode.sourcePid ?? '',
      landing: ThreadPostLanding.bodyEnd,
    );
    return target.isValid ? target : null;
  }

  Future<void> _openChapterInteractions(String surfaceIdentity) async {
    _cancelPendingReaderTap();
    if (!_isCurrentReaderSurface(surfaceIdentity)) {
      return;
    }
    final viewState = ref
        .read(novelReaderControllerProvider(_args))
        .asData
        ?.value;
    final target = viewState == null
        ? null
        : _chapterInteractionsTarget(viewState);
    if (target == null) return;
    if (_chapterInteractionsPendingOwner == surfaceIdentity &&
        _chapterInteractionsPendingTarget == target) {
      return;
    }
    if (_chapterInteractionsPendingOwner == surfaceIdentity) {
      _postRouteSession.invalidate();
    }
    setState(() {
      _chapterInteractionsPendingOwner = surfaceIdentity;
      _chapterInteractionsPendingTarget = target;
    });
    _overlayController.hideMenu();
    try {
      await _runWithSourceReadingSuspended(() async {
        if (!_isCurrentReaderSurface(surfaceIdentity)) return;
        final current = ref
            .read(novelReaderControllerProvider(_args))
            .asData
            ?.value;
        if (current == null || _chapterInteractionsTarget(current) != target) {
          return;
        }
        if (!mounted) return;
        await launchThreadPostRoute(
          context: context,
          session: _postRouteSession,
          resolver: ref.read(threadPostRouteResolverProvider),
          target: target,
          subject: NovelTextResolver.chapterTitle(
            AppLocalizations.of(context),
            current.currentEpisode.episodeTitle,
            current.currentEpisode.sourceTid,
          ),
          isCurrent: () {
            if (!_isCurrentReaderSurface(surfaceIdentity)) return false;
            final latest = ref
                .read(novelReaderControllerProvider(_args))
                .asData
                ?.value;
            return latest != null &&
                _chapterInteractionsTarget(latest) == target;
          },
        );
      });
    } finally {
      if (mounted &&
          _chapterInteractionsPendingOwner == surfaceIdentity &&
          _chapterInteractionsPendingTarget == target) {
        setState(() {
          _chapterInteractionsPendingOwner = null;
          _chapterInteractionsPendingTarget = null;
        });
      }
    }
  }

  String _imageRefererFor(NovelReaderViewState viewState) {
    final tid = viewState.currentEpisode.sourceTid.trim();
    if (tid.isEmpty) {
      return AppConfig.siteBaseUrl;
    }
    final page = viewState.currentEpisode.sourcePage;
    return Uri.parse(AppConfig.siteBaseUrl)
        .replace(
          path: '/forum.php',
          queryParameters: <String, String>{
            'mod': 'viewthread',
            'tid': tid,
            'mobile': '2',
            if (page != null && page > 1) 'page': page.toString(),
          },
        )
        .toString();
  }

  Future<void> _openFallbackSourceThread() async {
    final viewState = ref.read(novelReaderControllerProvider(_args)).value;
    if (viewState != null) {
      await _openSourceThread(viewState);
      return;
    }
    final tid =
        _sourceTidFromId(widget.initialEpisodeId) ??
        _sourceTidFromId(widget.novelId) ??
        widget.novelId;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ThreadDetailPage(tid: tid, subject: widget.novelId),
      ),
    );
  }

  Future<void> _openReaderLink(
    NovelReaderLink link,
    ForumWebViewExternalLauncher externalLauncher,
  ) async {
    final destination = const YamiboForumLinkResolver().resolve(link.url);
    if (destination?.kind == YamiboForumLinkKind.threadPost) {
      final owner = _postRouteOwner;
      await launchThreadPostRoute(
        context: context,
        session: _postRouteSession,
        resolver: ref.read(threadPostRouteResolverProvider),
        target: ThreadPostTarget.fromLink(
          tid: destination!.tid ?? '',
          pid: destination.pid ?? '',
          sourceUri: destination.uri,
          pageHint: destination.page,
        ),
        subject: link.text,
        isCurrent: () => owner != null && _isCurrentReaderSurface(owner),
      );
      return;
    }
    _postRouteSession.invalidate();
    if (destination?.kind == YamiboForumLinkKind.thread) {
      final tid = destination?.tid;
      if (tid != null && tid.trim().isNotEmpty) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ThreadDetailPage(tid: tid, subject: link.text),
          ),
        );
        return;
      }
    }
    final tid = link.tid;
    if (tid != null && tid.trim().isNotEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ThreadDetailPage(tid: tid, subject: link.text),
        ),
      );
      return;
    }
    if (destination?.kind == YamiboForumLinkKind.external) {
      final owner = _postRouteOwner;
      final sourceRoute = ModalRoute.of(context);
      if (await externalLauncher.launch(destination!.uri) || !mounted) return;
      await copyLinkWithFeedback(
        context,
        url: destination.uri.toString(),
        writeText: ref.read(clipboardTextWriterProvider).writeText,
        isCurrent: () =>
            owner != null &&
            _isCurrentReaderSurface(owner) &&
            sourceRoute?.isCurrent != false,
      );
      return;
    }
    final uri = Uri.tryParse(link.url);
    if (uri == null) {
      return;
    }
    final launched = await externalLauncher.launch(uri);
    if (!mounted || launched) {
      return;
    }
    _showReaderSnackBar(AppLocalizations.of(context).novelLinkOpenFailed);
  }

  Future<void> _openHtmlReaderImage(ThreadImageOpenRequest request) async {
    if (request.continuousImages.isEmpty) {
      final entry = request.initialEntry;
      if (entry != null) _copyNovelImageUrl(entry.url);
      return;
    }
    await _runWithReaderSemanticsSuspended(() async {
      if (!mounted) return;
      await Navigator.of(context).push(
        buildImageLightboxRoute<void>(
          builder: (_) => ThreadImageLightboxPage(
            request: request,
            imageReferer: ref.read(forumImageRefererProvider),
          ),
        ),
      );
    });
  }

  Future<void> _copyNovelImageUrl(String url) async {
    final value = url.trim();
    if (value.isEmpty) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) {
      return;
    }
    _showReaderSnackBar(AppLocalizations.of(context).novelImageLinkCopied);
  }

  void _showReaderSnackBar(String message) {
    showTransientSnackBar(
      context,
      message,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 120),
    );
  }

  Future<void> _updateWorkFromErrorView() async {
    final didSucceed = await ref
        .read(novelReaderControllerProvider(_args).notifier)
        .updateWork();
    if (!mounted || didSucceed) {
      return;
    }
    _showReaderSnackBar(AppLocalizations.of(context).novelWorkUpdateFailed);
  }

  String _novelTitle(NovelReaderViewState viewState) {
    final title = viewState.novel?.title.trim();
    if (title != null && title.isNotEmpty) {
      return title;
    }
    final episodeTitle = viewState.currentEpisode.episodeTitle.trim();
    if (episodeTitle.isNotEmpty) {
      return episodeTitle;
    }
    return NovelTextResolver.workTitle(
      AppLocalizations.of(context),
      '',
      widget.novelId,
    );
  }

  String? _sourceTidFromId(String value) {
    final parts = value.split(':');
    if (parts.length >= 3 && parts.first == 'novel') {
      final tid = parts[2].trim();
      return tid.isEmpty ? null : tid;
    }
    return null;
  }

  double _safeContentMaxWidth(NovelReaderTypography typography) {
    return typography.contentMaxWidth < 160 ? 160 : typography.contentMaxWidth;
  }
}

class NovelReaderChapterListSheet extends StatefulWidget {
  const NovelReaderChapterListSheet({
    super.key,
    required this.viewState,
    this.onToggleReadState,
    this.onDeleteBookmark,
    this.palette,
  });

  final NovelReaderViewState viewState;
  final Future<void> Function(String episodeId, bool isRead)? onToggleReadState;
  final Future<void> Function(String bookmarkId)? onDeleteBookmark;
  final ReaderPanelPalette? palette;

  static const double itemExtent = 72;

  @override
  State<NovelReaderChapterListSheet> createState() =>
      _NovelReaderChapterListSheetState();
}

class _NovelReaderChapterListSheetState
    extends State<NovelReaderChapterListSheet> {
  NovelReaderViewState get viewState => widget.viewState;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final episodesById = {
      for (final episode in viewState.episodes) episode.episodeId: episode,
    };
    final bookmarkEntries = [
      for (final bookmark in viewState.bookmarks)
        if (episodesById[bookmark.episodeId] case final episode?)
          ReaderBookmarkEntry(
            id: bookmark.bookmarkId,
            rowKey: Key('novel-reader-bookmark-${bookmark.bookmarkId}'),
            deleteKey: Key(
              'novel-reader-bookmark-delete-${bookmark.bookmarkId}',
            ),
            title: NovelTextResolver.chapterTitle(
              l10n,
              bookmark.title.isEmpty ? episode.episodeTitle : bookmark.title,
              episode.sourceTid,
            ),
            subtitle: bookmark.snippet.trim().isEmpty
                ? null
                : bookmark.snippet.trim(),
            isCurrent: bookmark.episodeId == viewState.currentEpisode.episodeId,
            onTap: () =>
                Navigator.of(context)
                    .pop(_NovelReaderCatalogSelection(episode)),
            onDelete: widget.onDeleteBookmark == null
                ? null
                : () =>
                      unawaited(widget.onDeleteBookmark!(bookmark.bookmarkId)),
          ),
    ];

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(
          height: math.min(
            media.size.height * 0.8,
            math.max(
              0,
              media.size.height -
                  media.viewInsets.bottom -
                  media.padding.vertical,
            ),
          ),
          child: ReaderContentPanel(
            key: const Key('novel-reader-chapter-list-sheet'),
            palette: widget.palette,
            bookmarks: bookmarkEntries,
            catalogBuilder: (context) =>
                LibraryChapterBrowser<NovelEpisodeItem>(
                  workId: viewState.currentEpisode.novelId,
                  keyPrefix: 'novel-reader-chapter',
                  currentId: viewState.currentEpisode.episodeId,
                  itemExtent: _chapterItemExtent(context),
                  entries: [
                    for (final episode in viewState.episodes)
                      ChapterSearchEntry(
                        id: episode.episodeId,
                        title: episode.episodeTitle,
                        metadata: [
                          episode.sourcePid ?? '',
                          episode.datelineText ?? '',
                        ],
                        value: episode,
                      ),
                  ],
                  rowBuilder: (context, episode, confirmSearch) =>
                      NovelReaderCatalogRow(
                        episode: episode,
                        currentEpisodeId: viewState.currentEpisode.episodeId,
                        readingProgress: viewState.readingProgress,
                        progressSnapshot: viewState.progressSnapshot,
                        bookmarkEpisodeIds: viewState.bookmarkEpisodeIds,
                        readingState: viewState.readingState,
                        onTap: () {
                          confirmSearch();
                          Navigator.of(context)
                              .pop(_NovelReaderCatalogSelection(episode));
                        },
                        onReadFromBeginning: () {
                          confirmSearch();
                          Navigator.of(context).pop(
                            _NovelReaderCatalogSelection(
                              episode,
                              fromBeginning: true,
                            ),
                          );
                        },
                        onToggleReadState: widget.onToggleReadState == null
                            ? null
                            : () => widget.onToggleReadState!(
                                episode.episodeId,
                                viewState
                                        .readingState
                                        ?.episodeStates[episode.episodeId]
                                        ?.isRead !=
                                    true,
                              ),
                      ),
                ),
          ),
        ),
      ),
    );
  }

  double _chapterItemExtent(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final title = textTheme.bodyLarge;
    final subtitle = textTheme.bodyMedium;
    // Keep fixed-extent navigation, with room for a wrapping progress subtitle
    // under accessibility scaling instead of clipping it inside a 72px row.
    return math.max(
      NovelReaderChapterListSheet.itemExtent,
      16 +
          scaler.scale(title?.fontSize ?? 16) * (title?.height ?? 1.5) +
          2 *
              scaler.scale(subtitle?.fontSize ?? 14) *
              (subtitle?.height ?? 1.5),
    );
  }
}

class _NovelReaderCatalogSelection {
  const _NovelReaderCatalogSelection(
    this.episode, {
    this.fromBeginning = false,
  });
  final NovelEpisodeItem episode;
  final bool fromBeginning;
}

class NovelReaderNextChapterTransition extends StatelessWidget {
  const NovelReaderNextChapterTransition({
    super.key,
    required this.nextEpisode,
    required this.onPressed,
  });

  final NovelEpisodeItem nextEpisode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      key: const Key('novel-reader-next-chapter-transition'),
      child: OutlinedButton.icon(
        key: const Key('novel-reader-next-chapter-button'),
        onPressed: onPressed,
        icon: const Icon(Icons.arrow_forward),
        label: Text(
          l10n.novelNextChapter(
            NovelTextResolver.chapterTitle(
              l10n,
              nextEpisode.episodeTitle,
              nextEpisode.sourceTid,
            ),
          ),
        ),
      ),
    );
  }
}

class NovelReaderErrorView extends ConsumerWidget {
  const NovelReaderErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onUpdateWork,
    required this.onOpenThread,
  });

  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onUpdateWork;
  final VoidCallback onOpenThread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          key: const Key('novel-reader-error-view'),
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.menu_book_outlined, size: 42),
                  const SizedBox(height: 16),
                  Text(
                    l10n.novelChapterUnavailable,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ref.watch(forumAvailabilityProvider).blocked
                        ? l10n.cacheOnlyReadMiss
                        : NovelTextResolver.readerFailure(l10n, error),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        key: const Key('novel-reader-error-retry'),
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.commonRetry),
                      ),
                      OutlinedButton.icon(
                        key: const Key('novel-reader-error-update-work'),
                        onPressed: onUpdateWork,
                        icon: const Icon(Icons.sync),
                        label: Text(l10n.novelUpdateWork),
                      ),
                      OutlinedButton.icon(
                        key: const Key('novel-reader-error-open-thread'),
                        onPressed: onOpenThread,
                        icon: const Icon(Icons.open_in_new),
                        label: Text(l10n.novelOpenSourceThread),
                      ),
                    ],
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
