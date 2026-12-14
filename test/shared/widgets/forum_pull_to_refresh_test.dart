import 'package:flutter/material.dart';

import '../../test_support/localized_test_app.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:y300/shared/widgets/forum_pull_to_refresh.dart';

void main() {
  group('ForumPullToRefresh', () {
    testWidgets('triggers onRefresh by dragging a list shorter than the '
        'viewport', (tester) async {
      var refreshCount = 0;

      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: ForumPullToRefresh(
              onRefresh: () async {
                refreshCount++;
              },
              child: ListView(
                key: const Key('short-list'),
                physics: ForumPullToRefresh.scrollPhysics,
                children: const [SizedBox(height: 40, child: Text('唯一一行'))],
              ),
            ),
          ),
        ),
      );

      await tester.fling(
        find.byKey(const Key('short-list')),
        const Offset(0, 320),
        1000,
      );
      await tester.pumpAndSettle();

      expect(refreshCount, 1);
    });

    testWidgets('uses the scheme primary color for the indicator', (
      tester,
    ) async {
      final theme = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7A4A2B)),
      );

      await tester.pumpWidget(
        LocalizedTestApp(
          theme: theme,
          home: Scaffold(
            body: ForumPullToRefresh(
              onRefresh: () async {},
              child: ListView(
                physics: ForumPullToRefresh.scrollPhysics,
                children: const [SizedBox(height: 40)],
              ),
            ),
          ),
        ),
      );

      final indicator = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      expect(indicator.color, theme.colorScheme.primary);
    });

    testWidgets(
      'enabled=false blocks pull-to-refresh without remounting child',
      (tester) async {
        var refreshCount = 0;
        final enabled = ValueNotifier<bool>(true);
        addTearDown(enabled.dispose);

        await tester.pumpWidget(
          LocalizedTestApp(
            home: Scaffold(
              body: ValueListenableBuilder<bool>(
                valueListenable: enabled,
                builder: (context, isEnabled, _) => ForumPullToRefresh(
                  enabled: isEnabled,
                  onRefresh: () async {
                    refreshCount++;
                  },
                  child: ListView(
                    key: const Key('pull-to-refresh-list'),
                    physics: ForumPullToRefresh.scrollPhysics,
                    children: const [SizedBox(height: 40, child: Text('唯一一行'))],
                  ),
                ),
              ),
            ),
          ),
        );

        final beforeElement = tester.element(
          find.byKey(const Key('pull-to-refresh-list')),
        );

        enabled.value = false;
        await tester.pump();
        expect(
          tester.element(find.byKey(const Key('pull-to-refresh-list'))),
          same(beforeElement),
        );

        await tester.fling(
          find.byKey(const Key('pull-to-refresh-list')),
          const Offset(0, 320),
          1000,
        );
        await tester.pumpAndSettle();
        expect(refreshCount, 0);

        enabled.value = true;
        await tester.pump();
        expect(
          tester.element(find.byKey(const Key('pull-to-refresh-list'))),
          same(beforeElement),
        );

        await tester.fling(
          find.byKey(const Key('pull-to-refresh-list')),
          const Offset(0, 320),
          1000,
        );
        await tester.pumpAndSettle();
        expect(refreshCount, 1);
      },
    );
  });
}
