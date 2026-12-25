import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/app/theme/app_theme_family.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/shared/widgets/image_lightbox/image_canvas_contrast_analyzer.dart';
import 'package:y300/shared/widgets/image_lightbox/image_lightbox_page.dart';

import '../../../test_support/localized_test_app.dart';

void main() {
  Widget buildHost({
    int itemCount = 3,
    int initialIndex = 0,
    bool eInk = false,
    Brightness brightness = Brightness.light,
    Color? eInkCanvasBackground,
    ImageCanvasContrastReport? Function(int index)? eInkContrastReportFor,
    Size resolvedSize = const Size(400, 3200),
    Future<String?> Function(int currentIndex, bool hasNavigated)? onBeforeExit,
    ValueChanged<String?>? onResult,
  }) {
    final theme = AppTheme.build(
      family: AppThemeFamily.warmPaper,
      brightness: brightness,
      eInkMode: eInk,
    );
    return LocalizedTestApp(
      theme: theme,
      darkTheme: theme,
      themeMode: brightness == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              key: const Key('open-lightbox'),
              onPressed: () async {
                final result = await Navigator.of(context).push<String>(
                  buildImageLightboxRoute<String>(
                    builder: (_) => EInkModeScope(
                      enabled: eInk,
                      child: ImageLightboxPage<String>(
                        itemCount: itemCount,
                        initialIndex: initialIndex,
                        initialAspectRatioFor: (_) =>
                            resolvedSize.width / resolvedSize.height,
                        eInkCanvasBackground: eInkCanvasBackground,
                        eInkContrastReportFor: eInkContrastReportFor,
                        onBeforeExit: onBeforeExit,
                        actionsFor: (_, index) => [
                          ImageLightboxAction(
                            key: const Key('test-lightbox-action'),
                            icon: Icons.link_rounded,
                            tooltip: 'copy-$index',
                            onPressed: () {},
                          ),
                        ],
                        itemBuilder: (context, index, onSizeResolved) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            onSizeResolved(resolvedSize);
                          });
                          return SizedBox(
                            key: ValueKey<String>('lightbox-item-$index'),
                            width: 100,
                            height: 800,
                            child: const ColoredBox(color: Colors.blueGrey),
                          );
                        },
                      ),
                    ),
                  ),
                );
                onResult?.call(result);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'single tap toggles HUD visibility and long image double-tap fits width',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildHost());
      await tester.tap(find.byKey(const Key('open-lightbox')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('image-lightbox-close-button')),
        findsOneWidget,
      );
      expect(find.text('1 / 3'), findsOneWidget);
      expect(
        find.byKey(const Key('image-lightbox-fit-toggle-button')),
        findsOneWidget,
      );

      // 单击隐藏工具栏
      await tester.tapAt(const Offset(200, 400));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      final closeOpacity = tester.widget<AnimatedOpacity>(
        find
            .ancestor(
              of: find.byKey(const Key('image-lightbox-close-button')),
              matching: find.byType(AnimatedOpacity),
            )
            .first,
      );
      expect(closeOpacity.opacity, 0.0);

      // 再次单击恢复工具栏
      await tester.tapAt(const Offset(200, 400));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      final restoredOpacity = tester.widget<AnimatedOpacity>(
        find
            .ancestor(
              of: find.byKey(const Key('image-lightbox-close-button')),
              matching: find.byType(AnimatedOpacity),
            )
            .first,
      );
      expect(restoredOpacity.opacity, 1.0);

      // 双击长图放大至满宽（4x）
      await tester.tapAt(const Offset(200, 400));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(const Offset(200, 400));
      await tester.pumpAndSettle();

      final zoomedTransform = tester.widget<Transform>(
        find.byKey(const Key('image-lightbox-transform')),
      );
      expect(zoomedTransform.transform.getMaxScaleOnAxis(), closeTo(4.0, 0.05));

      // 放大后竖向拖拽不应关闭灯箱
      await tester.drag(
        find.byKey(const Key('image-lightbox-page-view')),
        const Offset(0, 220),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ImageLightboxPage<String>), findsOneWidget);

      // 再次双击复位至 1x
      await tester.tapAt(const Offset(200, 400));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(const Offset(200, 400));
      await tester.pumpAndSettle();

      final resetTransform = tester.widget<Transform>(
        find.byKey(const Key('image-lightbox-transform')),
      );
      expect(resetTransform.transform.getMaxScaleOnAxis(), closeTo(1.0, 0.01));
    },
  );

  testWidgets(
    'pull down dismisses past threshold and springs back when short',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? receivedResult;
      await tester.pumpWidget(
        buildHost(
          onBeforeExit: (index, navigated) async => 'exit:$index:$navigated',
          onResult: (value) => receivedResult = value,
        ),
      );
      await tester.tap(find.byKey(const Key('open-lightbox')));
      await tester.pumpAndSettle();

      // 短距离下拉松手后回弹，不退出
      await tester.drag(
        find.byKey(const Key('image-lightbox-page-view')),
        const Offset(0, 40),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ImageLightboxPage<String>), findsOneWidget);

      // 超过阈值下拉退出并等待 onBeforeExit
      await tester.drag(
        find.byKey(const Key('image-lightbox-page-view')),
        const Offset(0, 180),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ImageLightboxPage<String>), findsNothing);
      expect(receivedResult, 'exit:0:false');
    },
  );

  testWidgets(
    'keyboard ArrowRight pages LTR and Escape exits with navigation result',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? receivedResult;
      await tester.pumpWidget(
        buildHost(
          eInk: true,
          onBeforeExit: (index, navigated) async => 'exit:$index:$navigated',
          onResult: (value) => receivedResult = value,
        ),
      );
      await tester.tap(find.byKey(const Key('open-lightbox')));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ImageLightboxPage<String>), findsNothing);
      expect(receivedResult, 'exit:1:true');
    },
  );

  testWidgets('HUD auto-hides after timeout and resets timer on paging', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    double hudOpacity() {
      return tester
          .widget<AnimatedOpacity>(
            find
                .ancestor(
                  of: find.byKey(const Key('image-lightbox-close-button')),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity;
    }

    await tester.pumpWidget(buildHost());
    await tester.tap(find.byKey(const Key('open-lightbox')));
    await tester.pumpAndSettle();
    expect(hudOpacity(), 1.0);

    // 3 秒无操作后自动隐藏
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(hudOpacity(), 0.0);

    // 单击重新唤出
    await tester.tapAt(const Offset(200, 400));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(hudOpacity(), 1.0);

    // 2 秒后翻页，重置 3 秒计时器，再过 2 秒仍应保持显示
    await tester.pump(const Duration(seconds: 2));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(hudOpacity(), 1.0);

    // 再过 1.1 秒到达完整 3 秒无操作，自动隐藏
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(hudOpacity(), 0.0);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(ImageLightboxPage<String>), findsNothing);
  });

  testWidgets(
    'non-eInk keeps black backdrop, light status icons, and hides bg toggle',
    (tester) async {
      await tester.pumpWidget(
        buildHost(
          eInk: false,
          eInkContrastReportFor: (_) => const ImageCanvasContrastReport(
            analyzedCanvasColor: Colors.white,
            issue: ImageCanvasContrastIssue.transparentLowContrast,
            recommendedToggleColor: Colors.black,
            transparentRatio: 0.6,
            lowContrastForegroundRatio: 0.9,
            edgeBlendRatio: 1.0,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open-lightbox')));
      await tester.pumpAndSettle();

      final backdrop = tester.widget<ColoredBox>(
        find.byKey(const Key('image-lightbox-backdrop')),
      );
      expect(backdrop.color, Colors.black);
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find
            .ancestor(
              of: find.byKey(const Key('image-lightbox-backdrop')),
              matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
            )
            .first,
      );
      expect(region.value.statusBarIconBrightness, Brightness.light);
      expect(
        find.byKey(const Key('image-lightbox-background-toggle-button')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'eInk light adapts backdrop, toggles on flagged page, and resets on paging',
    (tester) async {
      const flaggedReport = ImageCanvasContrastReport(
        analyzedCanvasColor: Color(0xFFFFFFFF),
        issue: ImageCanvasContrastIssue.edgeBlendsWithCanvas,
        recommendedToggleColor: Colors.black,
        transparentRatio: 0.0,
        lowContrastForegroundRatio: 0.0,
        edgeBlendRatio: 0.95,
      );
      const normalReport = ImageCanvasContrastReport(
        analyzedCanvasColor: Color(0xFFFFFFFF),
        issue: ImageCanvasContrastIssue.none,
        recommendedToggleColor: Colors.black,
        transparentRatio: 0.0,
        lowContrastForegroundRatio: 0.0,
        edgeBlendRatio: 0.1,
      );
      await tester.pumpWidget(
        buildHost(
          eInk: true,
          brightness: Brightness.light,
          eInkContrastReportFor: (index) =>
              index == 0 ? flaggedReport : normalReport,
        ),
      );
      await tester.tap(find.byKey(const Key('open-lightbox')));
      await tester.pumpAndSettle();

      ColoredBox backdrop() => tester.widget<ColoredBox>(
        find.byKey(const Key('image-lightbox-backdrop')),
      );
      AnnotatedRegion<SystemUiOverlayStyle> region() =>
          tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find
                .ancestor(
                  of: find.byKey(const Key('image-lightbox-backdrop')),
                  matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
                )
                .first,
          );

      expect(backdrop().color, const Color(0xFFFFFFFF));
      expect(region().value.statusBarIconBrightness, Brightness.dark);
      final toggleFinder = find.byKey(
        const Key('image-lightbox-background-toggle-button'),
      );
      expect(toggleFinder, findsOneWidget);

      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      expect(backdrop().color, Colors.black);
      expect(region().value.statusBarIconBrightness, Brightness.light);
      expect(toggleFinder, findsOneWidget);

      // 翻至正常图片后恢复默认纯白底色并隐藏切换按钮
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(backdrop().color, const Color(0xFFFFFFFF));
      expect(region().value.statusBarIconBrightness, Brightness.dark);
      expect(toggleFinder, findsNothing);

      // 切回问题图片后恢复该图手动切换过的黑底状态
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(backdrop().color, Colors.black);
      expect(toggleFinder, findsOneWidget);
    },
  );

  testWidgets('eInk dark and explicit canvas override match target polarity', (
    tester,
  ) async {
    await tester.pumpWidget(buildHost(eInk: true, brightness: Brightness.dark));
    await tester.tap(find.byKey(const Key('open-lightbox')));
    await tester.pumpAndSettle();

    final darkBackdrop = tester.widget<ColoredBox>(
      find.byKey(const Key('image-lightbox-backdrop')),
    );
    expect(darkBackdrop.color, const Color(0xFF000000));
    expect(
      find.byKey(const Key('image-lightbox-background-toggle-button')),
      findsNothing,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      buildHost(
        eInk: true,
        brightness: Brightness.light,
        eInkCanvasBackground: const Color(0xFF222222),
      ),
    );
    await tester.tap(find.byKey(const Key('open-lightbox')));
    await tester.pumpAndSettle();
    final overrideBackdrop = tester.widget<ColoredBox>(
      find.byKey(const Key('image-lightbox-backdrop')),
    );
    expect(overrideBackdrop.color, const Color(0xFF222222));
  });
}
