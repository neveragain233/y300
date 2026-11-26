import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/novel/data/models/novel_models.dart';
import 'package:y300/features/novel/presentation/widgets/novel_eink_swipe_detector.dart';
import 'package:y300/features/novel/presentation/widgets/novel_reader_page_motion.dart';

void main() {
  testWidgets('NovelEInkSwipeDetector returns child directly when disabled', (
    tester,
  ) async {
    var turns = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: NovelEInkSwipeDetector(
          enabled: false,
          reverse: false,
          onTurnPage: (_) => turns++,
          child: const ColoredBox(
            color: Colors.white,
            child: SizedBox(width: 300, height: 400),
          ),
        ),
      ),
    );
    expect(find.byType(GestureDetector), findsNothing);
    await tester.drag(find.byType(ColoredBox), const Offset(-120, 0));
    expect(turns, 0);
  });

  testWidgets(
    'NovelEInkSwipeDetector maps LTR and RTL swipes to discrete turns',
    (tester) async {
      final deltas = <int>[];
      var reverse = false;

      Future<void> pumpDetector() async {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
              width: 300,
              height: 400,
              child: NovelEInkSwipeDetector(
                enabled: true,
                reverse: reverse,
                onTurnPage: deltas.add,
                child: const ColoredBox(color: Colors.white),
              ),
            ),
          ),
        );
      }

      await pumpDetector();
      // 低于阈值不翻页
      await tester.drag(find.byType(ColoredBox), const Offset(-12, 0));
      expect(deltas, isEmpty);

      // LTR 向左轻划 -> 下一页 (+1)，向右轻划 -> 上一页 (-1)
      await tester.drag(find.byType(ColoredBox), const Offset(-80, 0));
      await tester.drag(find.byType(ColoredBox), const Offset(80, 0));
      expect(deltas, [1, -1]);

      deltas.clear();
      reverse = true;
      await pumpDetector();
      // RTL 向右轻划 -> 下一页 (+1)，向左轻划 -> 上一页 (-1)
      await tester.drag(find.byType(ColoredBox), const Offset(80, 0));
      await tester.drag(find.byType(ColoredBox), const Offset(-80, 0));
      expect(deltas, [1, -1]);
    },
  );

  testWidgets('EInkModeScope disables swipe physics and avoids fade layer', (
    tester,
  ) async {
    final controller = PageController();
    addTearDown(controller.dispose);
    final events = <String>[];

    await tester.pumpWidget(
      EInkModeScope(
        enabled: true,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              final eInk = EInkModeScope.of(context);
              return NovelEInkSwipeDetector(
                enabled: eInk,
                reverse: false,
                onTurnPage: (delta) async {
                  events.add('ripple');
                  await Future<void>.delayed(Duration.zero);
                  events.add('jump');
                  controller.jumpToPage(controller.page!.round() + delta);
                },
                child: PageView.builder(
                  controller: controller,
                  physics: eInk
                      ? const NeverScrollableScrollPhysics()
                      : const PageScrollPhysics(),
                  itemCount: 3,
                  itemBuilder: (context, index) => NovelReaderPageTransition(
                    controller: controller,
                    index: index,
                    effect: eInk
                        ? NovelReaderPageEffect.slide
                        : NovelReaderPageEffect.paper,
                    reverse: false,
                    paperColor: Colors.white,
                    child: Text('Page $index'),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    final pageView = tester.widget<PageView>(find.byType(PageView));
    expect(pageView.physics, isA<NeverScrollableScrollPhysics>());
    final transition = tester.widget<NovelReaderPageTransition>(
      find.byType(NovelReaderPageTransition).first,
    );
    expect(transition.effect, NovelReaderPageEffect.slide);

    await tester.drag(find.byType(PageView), const Offset(-120, 0));
    await tester.pump(Duration.zero);
    await tester.pump();
    expect(events, ['ripple', 'jump']);
    expect(controller.page, 1);
  });
}
