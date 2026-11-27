import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/loading.dart' as prism_loading;
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_loading_indicator.dart';

void main() {
  Widget host(Widget child, {bool eInkMode = false}) {
    return MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: EInkModeScope(
        enabled: eInkMode,
        child: Scaffold(body: child),
      ),
    );
  }

  group('AppProgressSpinner', () {
    testWidgets('renders CircularProgressIndicator in standard mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const Center(child: AppProgressSpinner(strokeWidth: 2))),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets(
      'suppresses indeterminate spinner and renders fallback in eInk mode',
      (tester) async {
        await tester.pumpWidget(
          host(
            const Center(
              child: AppProgressSpinner(
                strokeWidth: 2,
                fallback: Icon(Icons.hourglass_empty),
              ),
            ),
            eInkMode: true,
          ),
        );

        await tester.pumpAndSettle();

        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
      },
    );

    testWidgets('keeps determinate spinner static in eInk mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const Center(child: AppProgressSpinner(value: 0.4, strokeWidth: 2)),
          eInkMode: true,
        ),
      );

      await tester.pumpAndSettle();

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.value, 0.4);
    });
  });

  group('AppLinearLoadingBar', () {
    testWidgets('renders LinearProgressIndicator in standard mode', (
      tester,
    ) async {
      await tester.pumpWidget(host(const AppLinearLoadingBar()));

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('hides indeterminate bar in eInk mode', (tester) async {
      await tester.pumpWidget(
        host(const AppLinearLoadingBar(), eInkMode: true),
      );

      await tester.pumpAndSettle();

      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('keeps determinate bar static in eInk mode', (tester) async {
      await tester.pumpWidget(
        host(const AppLinearLoadingBar(value: 0.6), eInkMode: true),
      );

      await tester.pumpAndSettle();

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.value, 0.6);
    });
  });

  group('AppCenteredLoadingView', () {
    testWidgets('renders static label instead of spinner in eInk mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const AppCenteredLoadingView(label: '加载中…'), eInkMode: true),
      );

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('加载中…'), findsOneWidget);
    });
  });

  group('AppRefreshIndicator', () {
    testWidgets('uses noSpinner RefreshIndicator in eInk mode and settles', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          AppRefreshIndicator(
            onRefresh: () async {},
            child: ListView(children: const [ListTile(title: Text('item'))]),
          ),
          eInkMode: true,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(RefreshIndicator), findsOneWidget);
    });
  });

  group('prism_ui loading animations under disableAnimations', () {
    testWidgets('ActivityIndicator, page, and LoadingBar settle immediately', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Column(
              children: [
                prism_loading.ActivityIndicator(),
                prism_loading.ActivityIndicator.page(),
                prism_loading.LoadingBar(active: true),
              ],
            ),
          ),
          eInkMode: true,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(prism_loading.ActivityIndicator), findsNWidgets(2));
      expect(find.byType(prism_loading.LoadingBar), findsOneWidget);
    });
  });
}
