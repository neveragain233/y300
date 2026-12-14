import 'package:flutter/material.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';

import '../../test_support/localized_test_app.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/popup.dart' as prism;
import 'package:y300/shared/widgets/native_page_dropdown_button.dart';

void main() {
  testWidgets('opens near the current page and lazily builds page rows', (
    tester,
  ) async {
    int? selectedPage;
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: Center(
            child: NativePageDropdownButton(
              buttonKey: const Key('test-page-button'),
              menuKeyPrefix: 'test',
              currentPage: 75,
              lastPage: 100,
              hasMore: true,
              enabled: true,
              label: '第 75 页',
              style: TextButton.styleFrom(),
              onSelected: (page) => selectedPage = page,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('test-page-button')));
    await tester.pumpAndSettle();

    expect(find.byType(prism.PopupMenu), findsOneWidget);
    expect(find.byKey(const Key('test-page-list')), findsOneWidget);
    expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
    expect(find.text(' / 100'), findsOneWidget);
    expect(
      tester.getCenter(find.byKey(const Key('test-page-menu'))).dx,
      closeTo(
        tester.getCenter(find.byKey(const Key('test-page-button'))).dx,
        1,
      ),
    );
    expect(find.byKey(const Key('test-page-option-75')), findsOneWidget);
    expect(find.byKey(const Key('test-page-option-1')), findsNothing);

    await tester.tap(find.byKey(const Key('test-page-option-78')));
    await tester.pumpAndSettle();

    expect(selectedPage, 78);
    expect(find.byKey(const Key('test-page-list')), findsNothing);
  });

  testWidgets('unknown total only exposes the next known reachable page', (
    tester,
  ) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: Center(
            child: NativePageDropdownButton(
              buttonKey: const Key('unknown-total-page-button'),
              menuKeyPrefix: 'unknown-total',
              currentPage: 4,
              lastPage: null,
              hasMore: true,
              enabled: true,
              label: '第 4 页',
              style: TextButton.styleFrom(),
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('unknown-total-page-button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('unknown-total-page-option-5')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('unknown-total-page-option-6')), findsNothing);
  });

  testWidgets('large page counts build lazily and push onto root navigator', (
    tester,
  ) async {
    final root = GlobalKey<NavigatorState>();
    final nested = GlobalKey<NavigatorState>();
    int? selectedPage;
    await tester.pumpWidget(
      LocalizedTestApp(
        navigatorKey: root,
        home: Scaffold(
          body: Navigator(
            key: nested,
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: NativePageDropdownButton(
                      buttonKey: const Key('large-page-button'),
                      menuKeyPrefix: 'large',
                      currentPage: 1000,
                      lastPage: 2000,
                      hasMore: true,
                      enabled: true,
                      label: '第 1000 页',
                      style: TextButton.styleFrom(),
                      onSelected: (page) => selectedPage = page,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('large-page-button')));
    await tester.pumpAndSettle();

    final menuFinder = find.byKey(const Key('large-page-menu'));
    expect(menuFinder, findsOneWidget);
    expect(Navigator.of(tester.element(menuFinder)), same(root.currentState));
    expect(
      Navigator.of(tester.element(menuFinder)),
      isNot(same(nested.currentState)),
    );
    expect(find.byKey(const Key('large-page-option-1000')), findsOneWidget);
    expect(find.byKey(const Key('large-page-option-1')), findsNothing);
    expect(find.byKey(const Key('large-page-option-2000')), findsNothing);

    await tester.tap(find.byKey(const Key('large-page-option-1001')));
    await tester.pumpAndSettle();
    expect(selectedPage, 1001);
  });

  testWidgets(
    'single-page picker disables button and hides dropdown affordance',
    (tester) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: Center(
              child: NativePageDropdownButton(
                buttonKey: const Key('single-page-button'),
                menuKeyPrefix: 'single',
                currentPage: 1,
                lastPage: 1,
                hasMore: false,
                enabled: true,
                label: '第1页',
                style: TextButton.styleFrom(),
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      final button = tester.widget<TextButton>(
        find.descendant(
          of: find.byKey(const Key('single-page-button')),
          matching: find.byType(TextButton),
        ),
      );
      expect(button.onPressed, isNull);
      expect(find.byIcon(Icons.arrow_drop_down), findsNothing);
      expect(find.text(' / 1'), findsNothing);
    },
  );

  testWidgets(
    'long page lists expose jump-to-page AppFormDialog with validation',
    (tester) async {
      int? selectedPage;
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: Center(
              child: NativePageDropdownButton(
                buttonKey: const Key('jump-page-button'),
                menuKeyPrefix: 'jump',
                currentPage: 1,
                lastPage: 100,
                hasMore: true,
                enabled: true,
                label: '第1页',
                style: TextButton.styleFrom(),
                onSelected: (page) => selectedPage = page,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('jump-page-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('jump-jump-page-action')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('jump-jump-page-dialog')), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.enterText(
        find.byKey(const Key('jump-jump-page-input')),
        '101',
      );
      await tester.tap(find.byKey(const Key('jump-jump-page-confirm')));
      await tester.pumpAndSettle();
      expect(selectedPage, isNull);
      expect(find.byKey(const Key('jump-jump-page-dialog')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('jump-jump-page-input')),
        '42',
      );
      await tester.tap(find.byKey(const Key('jump-jump-page-confirm')));
      await tester.pumpAndSettle();
      expect(selectedPage, 42);
      expect(find.byKey(const Key('jump-jump-page-dialog')), findsNothing);
    },
  );

  testWidgets(
    'clamps menu height on short landscape screens without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(600, 320);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NativePageDropdownButton(
                  buttonKey: const Key('short-screen-page-button'),
                  menuKeyPrefix: 'short-screen',
                  currentPage: 50,
                  lastPage: 100,
                  hasMore: true,
                  enabled: true,
                  label: '第50页',
                  style: TextButton.styleFrom(),
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('short-screen-page-button')));
      await tester.pumpAndSettle();

      final menuFinder = find.byKey(const Key('short-screen-page-menu'));
      expect(menuFinder, findsOneWidget);
      final menuRect = tester.getRect(menuFinder);
      expect(menuRect.top, greaterThanOrEqualTo(0));
      expect(menuRect.bottom, lessThanOrEqualTo(320));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('ignores menu selection when disabled while menu is open', (
    tester,
  ) async {
    int? selectedPage;
    final enabled = ValueNotifier<bool>(true);
    addTearDown(enabled.dispose);

    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: Center(
            child: ValueListenableBuilder<bool>(
              valueListenable: enabled,
              builder: (context, isEnabled, _) => NativePageDropdownButton(
                buttonKey: const Key('guarded-page-button'),
                menuKeyPrefix: 'guarded',
                currentPage: 1,
                lastPage: 5,
                hasMore: true,
                enabled: isEnabled,
                label: '第1页',
                style: TextButton.styleFrom(),
                onSelected: (page) => selectedPage = page,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('guarded-page-button')));
    await tester.pumpAndSettle();
    enabled.value = false;
    await tester.pump();
    await tester.tap(find.byKey(const Key('guarded-page-option-3')));
    await tester.pumpAndSettle();

    expect(selectedPage, isNull);
  });

  testWidgets(
    'e-ink mode replaces loading spinner with text and opens jump dialog',
    (tester) async {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: EInkModeScope(
            enabled: true,
            child: Scaffold(
              body: Center(
                child: NativePageDropdownButton(
                  buttonKey: const Key('eink-loading-page-button'),
                  menuKeyPrefix: 'eink-loading',
                  currentPage: 1,
                  lastPage: 20,
                  hasMore: true,
                  enabled: true,
                  isLoading: true,
                  label: '第1页',
                  style: TextButton.styleFrom(),
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.byKey(const Key('native-pagination-loading-text')),
        findsOneWidget,
      );

      int? selectedPage;
      await tester.pumpWidget(
        LocalizedTestApp(
          home: EInkModeScope(
            enabled: true,
            child: Scaffold(
              body: Center(
                child: NativePageDropdownButton(
                  buttonKey: const Key('eink-jump-page-button'),
                  menuKeyPrefix: 'eink-jump',
                  currentPage: 1,
                  lastPage: 20,
                  hasMore: true,
                  enabled: true,
                  label: '第1页',
                  style: TextButton.styleFrom(),
                  onSelected: (page) => selectedPage = page,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('eink-jump-page-button')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('eink-jump-jump-page-action')));
      await tester.pump();
      expect(
        find.byKey(const Key('eink-jump-jump-page-dialog')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const Key('eink-jump-jump-page-input')),
        '12',
      );
      await tester.tap(find.byKey(const Key('eink-jump-jump-page-confirm')));
      await tester.pump();
      expect(selectedPage, 12);
    },
  );
}
