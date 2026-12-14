import 'package:continuous_image_geometry/continuous_image_geometry.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';

import '../../../../test_support/localized_test_app.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:y300/core/eink/eink_hardware_page_keys.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/core/eink/eink_page_ripple.dart';
import 'package:y300/core/eink/eink_paging_router.dart';
import 'package:y300/features/library_shared/presentation/reader/reader.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/hardware_page_keys_provider.dart';
import 'package:y300/features/cache/data/providers/image_cache_providers.dart';
import 'package:y300/features/cache/domain/models/forum_image_load_spec.dart';
import 'package:y300/features/cache/domain/models/image_cache_models.dart';
import 'package:y300/features/cache/domain/services/forum_image_precache_service.dart';
import 'package:y300/features/reader_shared/domain/continuous_image/continuous_image.dart';
import 'package:y300/features/reader_shared/presentation/continuous_image/continuous_image_reader_view.dart';
import 'package:y300/features/reader_shared/presentation/engine/engine.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'reader_pref_mode': 'ltr',
    });
  });

  testWidgets('slider unlocks when capability seek callback fails', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final recorder = _RecordingDiagnosticRecorder();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          forumImagePrecacheServiceProvider.overrideWithValue(
            _NoopForumImagePrecacheService(),
          ),
        ],
        child: LocalizedTestApp(
          home: ImageReaderEngine(
            capability: _ThrowingSeekCapability(recorder),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    await tester.tapAt(
      tester.getCenter(find.byKey(const Key('shared-reader-center-tap-zone'))),
    );
    await tester.pump(const Duration(milliseconds: 330));
    await tester.pump(const Duration(milliseconds: 260));

    final sliderFinder = find.byKey(const Key('shared-reader-progress-slider'));
    final gesture = await tester.startGesture(tester.getCenter(sliderFinder));
    await gesture.moveBy(Offset(tester.getSize(sliderFinder).width * 0.42, 0));
    await gesture.up();
    await tester.pump();
    await tester.pump();

    expect(tester.widget<Slider>(sliderFinder).onChanged, isNotNull);
    expect(
      recorder.events.any(
        (event) =>
            event.type == ContinuousImageDiagnosticEventType.seekFailed &&
            event.result == 'StateError',
      ),
      isTrue,
    );
  });

  testWidgets(
    'height-fit wide page pans internally and only edge turn saves progress',
    (tester) async {
      SharedPreferences.setMockInitialValues(const <String, Object>{
        'reader_pref_mode': 'ltr',
        'reader_pref_page_fit': 'fitHeight',
      });
      tester.view.physicalSize = const Size(600, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final capability = _RecordingPagedCapability();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            forumImagePrecacheServiceProvider.overrideWithValue(
              _NoopForumImagePrecacheService(),
            ),
          ],
          child: LocalizedTestApp(
            home: ImageReaderEngine(capability: capability),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();

      final activeSurface = find.byKey(
        const ValueKey<String>(
          'reader-paged-fit-paged-owner-paged-owner:1-fitHeight-ltr',
        ),
      );
      expect(activeSurface, findsOneWidget);
      expect(
        tester.widget<PageView>(find.byType(PageView)).physics,
        isA<NeverScrollableScrollPhysics>(),
      );
      final innerScroll = find.descendant(
        of: activeSurface,
        matching: find.byType(SingleChildScrollView),
      );
      final innerController = tester
          .widget<SingleChildScrollView>(innerScroll)
          .controller!;

      await tester.drag(innerScroll, const Offset(-120, 0));
      await tester.pump();
      expect(innerController.offset, greaterThan(0));
      expect(capability.progressIndexes, isEmpty);

      innerController.jumpTo(innerController.position.maxScrollExtent);
      await tester.drag(innerScroll, const Offset(-80, 0));
      await tester.pumpAndSettle();

      expect(capability.progressIndexes, <int>[2]);
    },
  );

  testWidgets('vertical mode does not build the paged fit surface', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'reader_pref_mode': 'vertical',
      'reader_pref_page_fit': 'fitWidth',
    });
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          forumImagePrecacheServiceProvider.overrideWithValue(
            _NoopForumImagePrecacheService(),
          ),
        ],
        child: LocalizedTestApp(
          home: ImageReaderEngine(capability: _RecordingPagedCapability()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(ReaderPagedImageFitSurface), findsNothing);
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets(
    'decoded dimensions remove internal vertical slot padding at zero spacing',
    (tester) async {
      SharedPreferences.setMockInitialValues(const <String, Object>{
        'reader_pref_mode': 'vertical',
        'reader_pref_page_fit': 'fitWidth',
        'reader_pref_page_spacing': 0.0,
      });
      tester.view.physicalSize = const Size(600, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            forumImagePrecacheServiceProvider.overrideWithValue(
              _NoopForumImagePrecacheService(),
            ),
          ],
          child: LocalizedTestApp(
            home: ImageReaderEngine(
              capability: _DecodedVerticalDimensionCapability(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      final reader = tester.widget<ContinuousImageReaderView>(
        find.byType(ContinuousImageReaderView),
      );
      expect(reader.items, hasLength(2));
      expect(reader.items.map((item) => item.spacingAfter), everyElement(0));
      expect(
        reader.items.map((item) => item.knownDimensionSource),
        everyElement(ContinuousImageDimensionSource.decodedImage),
      );

      final firstSlot = tester.getRect(
        find.byKey(const ValueKey<String>('image-reader-engine-image-slot-0')),
      );
      final secondSlot = tester.getRect(
        find.byKey(const ValueKey<String>('image-reader-engine-image-slot-1')),
      );
      final firstImage = tester.getRect(
        find.byKey(const ValueKey<String>('decoded-vertical-image-0')),
      );

      // The HTML hint reserves 1200dp (600 / 0.5), while the decoded image is
      // 600x300. The final slot must follow the decoded 2:1 ratio so the
      // image does not sit inside a taller box that looks like page spacing.
      expect(firstSlot.height, closeTo(300, 0.5));
      expect(firstImage.height, closeTo(firstSlot.height, 0.5));
      expect(secondSlot.top - firstSlot.bottom, closeTo(0, 0.5));
    },
  );

  testWidgets('loading indicator color contrasts reader backgrounds', (
    tester,
  ) async {
    Future<Color> resolveColor(String background) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'reader_pref_mode': 'ltr',
        'reader_pref_background': background,
      });
      final capability = _RecordingPagedCapability();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            forumImagePrecacheServiceProvider.overrideWithValue(
              _NoopForumImagePrecacheService(),
            ),
          ],
          child: LocalizedTestApp(
            home: ImageReaderEngine(capability: capability),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final color = capability.loadingIndicatorColors.last;
      await tester.pumpWidget(const SizedBox.shrink());
      return color;
    }

    expect(await resolveColor('black'), Colors.white70);
    expect(await resolveColor('gray'), Colors.white70);
    expect(await resolveColor('white'), Colors.black54);
  });

  testWidgets('decoded dimensions replace a paged fallback aspect ratio', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'reader_pref_mode': 'ltr',
      'reader_pref_page_fit': 'fitHeight',
    });
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final capability = _DecodedDimensionCapability();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          forumImagePrecacheServiceProvider.overrideWithValue(
            _NoopForumImagePrecacheService(),
          ),
        ],
        child: LocalizedTestApp(
          home: ImageReaderEngine(capability: capability),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    await tester.pump();

    final surface = find.byKey(
      const ValueKey<String>(
        'reader-paged-fit-decoded-owner-decoded-item-fitHeight-ltr',
      ),
    );
    expect(
      find.descendant(
        of: surface,
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<PageView>(find.byType(PageView)).physics,
      isA<NeverScrollableScrollPhysics>(),
    );
    expect(
      capability.expectedDisplaySizes.last.width,
      greaterThan(tester.view.physicalSize.width),
    );
  });

  testWidgets('runtime eink mode sizes the paged image with contain', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'reader_pref_mode': 'ltr',
      'reader_pref_page_fit': 'fitWidth',
    });
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final capability = _DecodedDimensionCapability();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          forumImagePrecacheServiceProvider.overrideWithValue(
            _NoopForumImagePrecacheService(),
          ),
        ],
        child: EInkModeScope(
          enabled: true,
          child: LocalizedTestApp(
            home: ImageReaderEngine(capability: capability),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // fitWidth 在运行时墨水屏模式下收成 contain，画布与预解码尺寸同时跟随
    // 实际适配，而不是仍按页宽估算。
    expect(
      find.byKey(
        const ValueKey<String>(
          'reader-paged-fit-decoded-owner-decoded-item-contain-ltr',
        ),
      ),
      findsOneWidget,
    );
    // 800x600 视口、初始 0.7 比例：contain 为 420x600；若仍按 fitWidth
    // 会算出 800x1143，超过视口高度。
    expect(capability.expectedDisplaySizes.first, const Size(420, 600));
  });

  testWidgets('full mode leaves EPDC untouched while eink mode triggers it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'reader_pref_mode': 'ltr',
      'reader_pref_page_fit': 'fitWidth',
    });
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final ripple = _RecordingRippleService();

    Future<void> pumpReader({required bool eink}) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            forumImagePrecacheServiceProvider.overrideWithValue(
              _NoopForumImagePrecacheService(),
            ),
            einkPageRippleServiceProvider.overrideWithValue(ripple),
          ],
          child: EInkModeScope(
            enabled: eink,
            child: LocalizedTestApp(
              home: ImageReaderEngine(
                key: ValueKey<bool>(eink),
                capability: _RecordingPagedCapability(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();
    }

    Future<void> tapNextPage() async {
      await tester.tapAt(
        tester.getCenter(find.byKey(const Key('shared-reader-right-tap-zone'))),
      );
      await tester.pump(const Duration(milliseconds: 330));
    }

    await pumpReader(eink: false);
    await tapNextPage();
    expect(ripple.forwards, isEmpty);

    await pumpReader(eink: true);
    await tapNextPage();
    expect(ripple.forwards, <bool>[true]);
  });

  testWidgets('eink mode disables horizontal swipe and turns pages instantly', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'reader_pref_mode': 'ltr',
      'reader_pref_page_fit': 'fitWidth',
    });
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final capability = _RecordingPagedCapability();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          forumImagePrecacheServiceProvider.overrideWithValue(
            _NoopForumImagePrecacheService(),
          ),
          einkPageRippleServiceProvider.overrideWithValue(
            _RecordingRippleService(),
          ),
        ],
        child: EInkModeScope(
          enabled: true,
          child: LocalizedTestApp(
            home: ImageReaderEngine(capability: capability),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    final pageView = tester.widget<PageView>(find.byType(PageView));
    expect(pageView.physics, isA<NeverScrollableScrollPhysics>());
    final startPage = pageView.controller!.page!.round();

    // 墨水屏模式下横滑拖拽不翻页，只留点左右侧翻页。
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pump();
    expect(pageView.controller!.page, startPage);

    // 点击右侧热区在双击窗口结束后瞬间切到下一页，不播放翻页动画。
    await tester.tapAt(
      tester.getCenter(find.byKey(const Key('shared-reader-right-tap-zone'))),
    );
    await tester.pump(kDoubleTapTimeout);
    expect(pageView.controller!.page, startPage + 1);
  });

  testWidgets(
    'rtl mode flips progress bar, eink ripple, and optional hardware keys',
    (tester) async {
      SharedPreferences.setMockInitialValues(const <String, Object>{
        'reader_pref_mode': 'rtl',
        'reader_hardware_page_keys': true,
        'reader_hardware_page_key_direction': 'fixed',
      });
      tester.view.physicalSize = const Size(600, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ripple = _RecordingRippleService();
      final capability = _RecordingPagedCapability();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            forumImagePrecacheServiceProvider.overrideWithValue(
              _NoopForumImagePrecacheService(),
            ),
            einkPageRippleServiceProvider.overrideWithValue(ripple),
          ],
          child: EInkModeScope(
            enabled: true,
            child: LocalizedTestApp(
              home: ImageReaderEngine(capability: capability),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(ImageReaderEngine)),
      );
      await container.read(hardwarePageKeyDirectionModeProvider.future);
      await tester.pump();

      // 1. RTL 下点按左侧热区进入下一页（起始页 1 -> 2），EPDC 水波纹传 false（从左向右扫过）。
      await tester.tapAt(
        tester.getCenter(find.byKey(const Key('shared-reader-left-tap-zone'))),
      );
      await tester.pump(kDoubleTapTimeout);
      final pageView = tester.widget<PageView>(find.byType(PageView));
      expect(pageView.controller!.page!.round(), 2);
      expect(ripple.forwards, <bool>[false]);

      // 2. 进度条在 RTL 下为反向布局。
      await tester.tapAt(const Offset(300, 400));
      await tester.pump(kDoubleTapTimeout);
      final progressControl = tester.widget<ReaderProgressControl>(
        find.byType(ReaderProgressControl),
      );
      expect(progressControl.config.reversed, isTrue);
      // 关闭菜单以免拦截后续操作。
      await tester.tapAt(const Offset(300, 400));
      await tester.pump(kDoubleTapTimeout);

      // 3. 硬件键“保持不变”：上键=上一页(1)，下键=下一页(2)。
      final engineState = tester.allStates.whereType<EInkPageHandler>().single;
      engineState.pageUp();
      await tester.pump();
      expect(pageView.controller!.page!.round(), 1);
      expect(ripple.forwards.last, isTrue);

      engineState.pageDown();
      await tester.pump();
      expect(pageView.controller!.page!.round(), 2);
      expect(ripple.forwards.last, isFalse);

      // 先退回第 1 页再测“随模式变化”。
      engineState.pageUp();
      await tester.pump();
      expect(pageView.controller!.page!.round(), 1);

      // 4. 切换为“随模式变化”：RTL 下上键=下一页(2)，下键=上一页(1)。
      await container
          .read(hardwarePageKeyDirectionModeProvider.notifier)
          .setMode(HardwarePageKeyDirectionMode.followReadingMode);
      await tester.pump();
      engineState.pageUp();
      await tester.pump();
      expect(pageView.controller!.page!.round(), 2);
      expect(ripple.forwards.last, isFalse);

      engineState.pageDown();
      await tester.pump();
      expect(pageView.controller!.page!.round(), 1);
      expect(ripple.forwards.last, isTrue);
    },
  );

  testWidgets(
    'eink paged hardware keys reset zoom first before turning pages',
    (tester) async {
      SharedPreferences.setMockInitialValues(const <String, Object>{
        'reader_pref_mode': 'ltr',
        'reader_hardware_page_keys': true,
      });
      tester.view.physicalSize = const Size(600, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Future<
        ({
          _RecordingRippleService ripple,
          PageView pageView,
          EInkPageHandler handler,
        })
      >
      pumpEngine({required bool eink}) async {
        final ripple = _RecordingRippleService();
        final capability = _RecordingPagedCapability();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              forumImagePrecacheServiceProvider.overrideWithValue(
                _NoopForumImagePrecacheService(),
              ),
              einkPageRippleServiceProvider.overrideWithValue(ripple),
            ],
            child: EInkModeScope(
              enabled: eink,
              child: LocalizedTestApp(
                home: ImageReaderEngine(capability: capability),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        await tester.pump();
        return (
          ripple: ripple,
          pageView: tester.widget<PageView>(find.byType(PageView)),
          handler: tester.allStates.whereType<EInkPageHandler>().single,
        );
      }

      Future<void> doubleTapCenter() async {
        await tester.tapAt(const Offset(300, 400));
        await tester.pump(const Duration(milliseconds: 40));
        await tester.tapAt(const Offset(300, 400));
        await tester.pumpAndSettle();
      }

      double currentScale() => tester
          .widget<Transform>(
            find.byKey(const Key('reader-bounded-zoom-transform')),
          )
          .transform
          .getMaxScaleOnAxis();

      // 1. 墨水屏模式下放大后按“下键”：先复原，不翻页也不触发水波纹；再按才翻到下一页。
      final einkState = await pumpEngine(eink: true);
      await doubleTapCenter();
      expect(currentScale(), greaterThan(1.0));
      expect(einkState.handler.canPageUp, isTrue);
      expect(einkState.handler.canPageDown, isTrue);

      einkState.handler.pageDown();
      await tester.pump();
      expect(currentScale(), 1.0);
      expect(einkState.pageView.controller!.page!.round(), 1);
      expect(einkState.ripple.forwards, isEmpty);

      einkState.handler.pageDown();
      await tester.pump();
      expect(einkState.pageView.controller!.page!.round(), 2);
      expect(einkState.ripple.forwards, <bool>[true]);

      // 2. 再次放大后按“上键”：同样先复原，不翻页也不触发水波纹；再按才翻回上一页。
      await doubleTapCenter();
      expect(currentScale(), greaterThan(1.0));
      einkState.handler.pageUp();
      await tester.pump();
      expect(currentScale(), 1.0);
      expect(einkState.pageView.controller!.page!.round(), 2);
      expect(einkState.ripple.forwards, <bool>[true]);

      einkState.handler.pageUp();
      await tester.pump();
      expect(einkState.pageView.controller!.page!.round(), 1);
      expect(einkState.ripple.forwards, <bool>[true, false]);

      // 3. 非墨水屏模式下放大后按翻页键：同样先复原，再按才翻页（且不触发水波纹）。
      final normalState = await pumpEngine(eink: false);
      await doubleTapCenter();
      expect(currentScale(), greaterThan(1.0));
      normalState.handler.pageDown();
      await tester.pump();
      expect(currentScale(), 1.0);
      expect(normalState.pageView.controller!.page!.round(), 1);
      expect(normalState.ripple.forwards, isEmpty);

      normalState.handler.pageDown();
      await tester.pumpAndSettle();
      expect(normalState.pageView.controller!.page!.round(), 2);
      expect(normalState.ripple.forwards, isEmpty);
    },
  );
}

class _ThrowingSeekCapability extends ReaderCapability {
  _ThrowingSeekCapability(this._recorder);

  final ContinuousImageDiagnosticRecorder _recorder;

  @override
  ContinuousImageDiagnosticRecorder get diagnosticRecorder => _recorder;

  @override
  ReaderContent get content => ReaderContent(
    ownerId: 'reader-owner',
    initialIndex: 2,
    items: List<ContinuousImageItem>.generate(5, (index) {
      return ContinuousImageItem(
        ownerId: 'reader-owner',
        id: 'reader-owner:$index',
        url: 'https://img.test/$index.jpg',
        cacheKey: 'reader/$index',
        index: index,
        sourceKind: ContinuousImageSourceKind.threadImageReader,
        knownWidth: 200,
        knownHeight: 300,
      );
    }),
  );

  @override
  String? get imageReferer => null;

  @override
  ReaderTitleSpec titleFor(ReaderEngineContext context) {
    return ReaderTitleSpec(
      title: 'reader',
      subtitle: '${context.currentIndex + 1} / ${context.totalCount}',
    );
  }

  @override
  Widget buildImageContent(BuildContext context, ReaderImageBuildSpec spec) {
    return ColoredBox(
      color: Colors.black,
      child: Center(child: Text('${spec.index}')),
    );
  }

  @override
  Future<void> onSeek({required int index, required double offset}) {
    throw StateError('seek failed');
  }

  @override
  ImageCacheRequest cacheRequestFor(ContinuousImageItem item) {
    return ImageCacheRequest(
      cacheKey: item.cacheKey,
      sourceUrl: item.url,
      ownerType: ImageCacheOwnerType.thread,
      ownerId: item.ownerId,
      role: ImageCacheRole.threadInline,
      imageIndex: item.index,
      retentionClass: ImageRetentionClass.recentReader,
    );
  }
}

class _RecordingPagedCapability extends ReaderCapability {
  final List<int> progressIndexes = <int>[];
  final List<Color> loadingIndicatorColors = <Color>[];

  @override
  ReaderContent get content => ReaderContent(
    ownerId: 'paged-owner',
    initialIndex: 1,
    items: List<ContinuousImageItem>.generate(3, (index) {
      return ContinuousImageItem(
        ownerId: 'paged-owner',
        id: 'paged-owner:$index',
        url: 'https://img.test/paged-$index.jpg',
        cacheKey: 'reader/paged-$index',
        index: index,
        sourceKind: ContinuousImageSourceKind.threadImageReader,
        knownWidth: 1200,
        knownHeight: 400,
      );
    }),
  );

  @override
  String? get imageReferer => null;

  @override
  ReaderTitleSpec titleFor(ReaderEngineContext context) {
    return ReaderTitleSpec(
      title: 'reader',
      subtitle: '${context.currentIndex + 1} / ${context.totalCount}',
    );
  }

  @override
  Widget buildImageContent(BuildContext context, ReaderImageBuildSpec spec) {
    loadingIndicatorColors.add(spec.loadingIndicatorColor);
    return ColoredBox(
      color: Colors.black,
      child: Center(child: Text('${spec.index}')),
    );
  }

  @override
  void onScrollProgress({required int index, required double offset}) {
    progressIndexes.add(index);
  }

  @override
  ImageCacheRequest cacheRequestFor(ContinuousImageItem item) {
    return ImageCacheRequest(
      cacheKey: item.cacheKey,
      sourceUrl: item.url,
      ownerType: ImageCacheOwnerType.thread,
      ownerId: item.ownerId,
      role: ImageCacheRole.threadInline,
      imageIndex: item.index,
      retentionClass: ImageRetentionClass.recentReader,
    );
  }
}

class _DecodedDimensionCapability extends ReaderCapability {
  bool _reportedDimensions = false;
  final List<Size> expectedDisplaySizes = <Size>[];

  @override
  ReaderContent get content => const ReaderContent(
    ownerId: 'decoded-owner',
    initialIndex: 0,
    items: <ContinuousImageItem>[
      ContinuousImageItem(
        ownerId: 'decoded-owner',
        id: 'decoded-item',
        url: 'https://img.test/decoded.jpg',
        cacheKey: 'reader/decoded',
        index: 0,
        sourceKind: ContinuousImageSourceKind.threadImageReader,
        fallbackAspectRatio: 0.7,
      ),
    ],
  );

  @override
  String? get imageReferer => null;

  @override
  ReaderTitleSpec titleFor(ReaderEngineContext context) {
    return const ReaderTitleSpec(title: 'reader', subtitle: '1 / 1');
  }

  @override
  Widget buildImageContent(BuildContext context, ReaderImageBuildSpec spec) {
    expectedDisplaySizes.add(spec.expectedDisplaySize);
    if (!_reportedDimensions) {
      _reportedDimensions = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        spec.onDimensionsResolved(const Size(1200, 400));
      });
    }
    return const ColoredBox(color: Colors.black);
  }

  @override
  ImageCacheRequest cacheRequestFor(ContinuousImageItem item) {
    return ImageCacheRequest(
      cacheKey: item.cacheKey,
      sourceUrl: item.url,
      ownerType: ImageCacheOwnerType.thread,
      ownerId: item.ownerId,
      role: ImageCacheRole.threadInline,
      imageIndex: item.index,
      retentionClass: ImageRetentionClass.recentReader,
    );
  }
}

class _DecodedVerticalDimensionCapability extends ReaderCapability {
  final Set<String> _reportedItemIds = <String>{};

  @override
  ReaderContent get content => const ReaderContent(
    ownerId: 'decoded-vertical-owner',
    initialIndex: 0,
    items: <ContinuousImageItem>[
      ContinuousImageItem(
        ownerId: 'decoded-vertical-owner',
        id: 'decoded-vertical-item-0',
        url: 'https://img.test/decoded-vertical-0.jpg',
        cacheKey: 'reader/decoded-vertical-0',
        index: 0,
        sourceKind: ContinuousImageSourceKind.threadImageReader,
        knownWidth: 200,
        knownHeight: 400,
        knownDimensionSource: ContinuousImageDimensionSource.html,
      ),
      ContinuousImageItem(
        ownerId: 'decoded-vertical-owner',
        id: 'decoded-vertical-item-1',
        url: 'https://img.test/decoded-vertical-1.jpg',
        cacheKey: 'reader/decoded-vertical-1',
        index: 1,
        sourceKind: ContinuousImageSourceKind.threadImageReader,
        knownWidth: 200,
        knownHeight: 400,
        knownDimensionSource: ContinuousImageDimensionSource.html,
      ),
    ],
  );

  @override
  String? get imageReferer => null;

  @override
  ReaderTitleSpec titleFor(ReaderEngineContext context) {
    return ReaderTitleSpec(
      title: 'reader',
      subtitle: '${context.currentIndex + 1} / ${context.totalCount}',
    );
  }

  @override
  Widget buildImageContent(BuildContext context, ReaderImageBuildSpec spec) {
    if (_reportedItemIds.add(spec.item.id)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        spec.onDimensionsResolved(const Size(600, 300));
      });
    }
    return Align(
      child: AspectRatio(
        aspectRatio: 2,
        child: ColoredBox(
          key: ValueKey<String>('decoded-vertical-image-${spec.index}'),
          color: Colors.black,
        ),
      ),
    );
  }

  @override
  ImageCacheRequest cacheRequestFor(ContinuousImageItem item) {
    return ImageCacheRequest(
      cacheKey: item.cacheKey,
      sourceUrl: item.url,
      ownerType: ImageCacheOwnerType.thread,
      ownerId: item.ownerId,
      role: ImageCacheRole.threadInline,
      imageIndex: item.index,
      retentionClass: ImageRetentionClass.recentReader,
    );
  }
}

class _RecordingDiagnosticRecorder
    implements ContinuousImageDiagnosticRecorder {
  final events = <ContinuousImageDiagnosticEvent>[];

  @override
  bool get enabled => true;

  @override
  void recordContinuousImage(ContinuousImageDiagnosticEvent event) {
    events.add(event);
  }
}

class _NoopForumImagePrecacheService implements ForumImagePrecacheService {
  @override
  Future<ForumImagePrecacheResult> ensureDiskCached(
    ForumImageLoadSpec spec,
  ) async {
    return const ForumImagePrecacheResult(success: true);
  }

  @override
  Future<ForumImagePrecacheResult> precacheDecoded({
    required BuildContext context,
    required ForumImageLoadSpec spec,
    Size? expectedDisplaySize,
  }) async {
    return const ForumImagePrecacheResult(success: true, decoded: true);
  }
}

class _RecordingRippleService implements EInkPageRippleService {
  final List<bool> forwards = <bool>[];

  @override
  Future<bool> triggerPageRipple({
    required bool forward,
    required EInkRippleSpeed speed,
  }) async {
    forwards.add(forward);
    return true;
  }
}
