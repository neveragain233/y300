import 'package:flutter_test/flutter_test.dart';
import 'package:y300/features/thread/domain/services/thread_viewport_page_step_planner.dart';

void main() {
  const planner = ThreadViewportPageStepPlanner();

  const phone = ThreadViewportDeviceProfile(
    viewportWidth: 390,
    effectiveViewportHeight: 700,
    isSquareishEInk7Inch: false,
  );

  final eInk7 = ThreadViewportDeviceProfile.detect(
    viewportWidth: 760,
    effectiveViewportHeight: 820,
    shortestSideInches: 4.2,
  );

  test('detects 7-inch 4:3 e-ink profile from physical inches and aspect', () {
    expect(eInk7.isSquareishEInk7Inch, isTrue);
    expect(phone.isSquareishEInk7Inch, isFalse);
  });

  test('advances by full effective viewport minus overlap in long text', () {
    final next = planner.planNextOffset(
      currentPixels: 0,
      minExtent: 0,
      maxExtent: 3000,
      forward: true,
      device: phone,
      floors: const <ThreadViewportFloorBox>[
        ThreadViewportFloorBox(pid: '1', top: 0, bottom: 2500),
      ],
      images: const <ThreadViewportImageBox>[],
    );
    // 700 - 56 = 644
    expect(next, closeTo(644, 1));
  });

  test(
    'does not go floor-by-floor in short replies, only snaps near header',
    () {
      final floors = <ThreadViewportFloorBox>[
        const ThreadViewportFloorBox(pid: '1', top: 0, bottom: 180),
        const ThreadViewportFloorBox(pid: '2', top: 180, bottom: 360),
        const ThreadViewportFloorBox(pid: '3', top: 360, bottom: 540),
        const ThreadViewportFloorBox(pid: '4', top: 540, bottom: 820),
      ];
      // At 0, floor 4 (540..820) has header exposed in bottom half and extends past 700.
      // Snaps to 540 instead of skipping floor 1-3 one-by-one.
      final next = planner.planNextOffset(
        currentPixels: 0,
        minExtent: 0,
        maxExtent: 2000,
        forward: true,
        device: phone,
        floors: floors,
        images: const <ThreadViewportImageBox>[],
      );
      expect(next, 540);
    },
  );

  test('keeps normal single-screen image intact without slicing', () {
    final images = <ThreadViewportImageBox>[
      const ThreadViewportImageBox(
        postId: '1',
        index: 0,
        top: 500,
        bottom: 950,
      ),
    ];
    final next = planner.planNextOffset(
      currentPixels: 0,
      minExtent: 0,
      maxExtent: 2000,
      forward: true,
      device: phone,
      floors: const <ThreadViewportFloorBox>[],
      images: images,
    );
    expect(next, 500);
  });

  test(
    'splits tall image evenly on 7-inch squareish e-ink with wider overlap',
    () {
      // 7-inch effective viewport = 820; image height = 2000 (top=400, bottom=2400).
      // Should align to 400 on entry, step evenly, and finish aligned at 2400 - 820 = 1580.
      final images = <ThreadViewportImageBox>[
        const ThreadViewportImageBox(
          postId: '1',
          index: 0,
          top: 400,
          bottom: 2400,
        ),
      ];

      final stops = <double>[];
      var current = 0.0;
      for (var i = 0; i < 6; i++) {
        final next = planner.planNextOffset(
          currentPixels: current,
          minExtent: 0,
          maxExtent: 3000,
          forward: true,
          device: eInk7,
          floors: const <ThreadViewportFloorBox>[],
          images: images,
        );
        expect(next, isNotNull);
        expect(next!, greaterThan(current + 0.5));
        stops.add(next);
        current = next;
        if (current >= 1580) break;
      }

      expect(stops.first, 400);
      expect(stops.last, 1580);
      // 3 stops: 400 -> 990 -> 1580 (overlap 230 > 14% of 820 = 114.8)
      expect(stops, <double>[400, 990, 1580]);

      // Symmetric backward traversal through the tall image
      final back1 = planner.planNextOffset(
        currentPixels: 1580,
        minExtent: 0,
        maxExtent: 3000,
        forward: false,
        device: eInk7,
        floors: const <ThreadViewportFloorBox>[],
        images: images,
      );
      expect(back1, 990);
      final back2 = planner.planNextOffset(
        currentPixels: 990,
        minExtent: 0,
        maxExtent: 3000,
        forward: false,
        device: eInk7,
        floors: const <ThreadViewportFloorBox>[],
        images: images,
      );
      expect(back2, 400);
    },
  );

  test(
    'applies 6% tall-image tolerance on 7-inch e-ink to avoid tiny extra page',
    () {
      // 820 * 1.04 = 852.8 (within 6% tolerance = 869.2) -> treated as single-screen image!
      final images = <ThreadViewportImageBox>[
        const ThreadViewportImageBox(
          postId: '1',
          index: 0,
          top: 500,
          bottom: 1352,
        ),
      ];
      final enter = planner.planNextOffset(
        currentPixels: 0,
        minExtent: 0,
        maxExtent: 3000,
        forward: true,
        device: eInk7,
        floors: const <ThreadViewportFloorBox>[],
        images: images,
      );
      expect(enter, 500);

      // From 500, next step leaves the image cleanly rather than snapping to 532 for 32px.
      final leave = planner.planNextOffset(
        currentPixels: 500,
        minExtent: 0,
        maxExtent: 3000,
        forward: true,
        device: eInk7,
        floors: const <ThreadViewportFloorBox>[],
        images: images,
      );
      expect(leave, greaterThan(1000));
    },
  );
}
