import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:y300/features/comic/domain/models/comic_download_queue_models.dart';
import 'package:y300/features/comic/domain/services/comic_progressive_download_policy.dart';

void main() {
  group('ComicDownloadPaceConfig', () {
    test('steady tier stays within 3-5s image interval and 40 batch limit', () {
      const config = ComicDownloadPaceConfig.steady;
      final random = math.Random(42);
      for (var i = 0; i < 20; i++) {
        final interval = config.nextImageInterval(random);
        expect(interval.inMilliseconds, inInclusiveRange(3000, 5000));
        final epRest = config.nextEpisodeRest(random);
        expect(epRest.inMilliseconds, inInclusiveRange(8000, 12000));
        final batchRest = config.nextBatchRest(random);
        expect(batchRest.inMilliseconds, inInclusiveRange(40000, 60000));
      }
      expect(config.batchImageLimit, 40);
    });

    test('gentle tier stays within 5-8s image interval and 25 batch limit', () {
      const config = ComicDownloadPaceConfig.gentle;
      final random = math.Random(7);
      for (var i = 0; i < 20; i++) {
        final interval = config.nextImageInterval(random);
        expect(interval.inMilliseconds, inInclusiveRange(5000, 8000));
        final epRest = config.nextEpisodeRest(random);
        expect(epRest.inMilliseconds, inInclusiveRange(16000, 24000));
        final batchRest = config.nextBatchRest(random);
        expect(batchRest.inMilliseconds, inInclusiveRange(75000, 105000));
      }
      expect(config.batchImageLimit, 25);
    });
  });

  group('ComicProgressiveBackoffPolicy', () {
    const policy = ComicProgressiveBackoffPolicy();

    test('rateLimited escalates 1m -> 3m -> 8m -> 15m then pauses', () {
      expect(
        policy
            .evaluate(
              code: ComicDownloadFailureCode.rateLimited,
              consecutiveRateLimits: 1,
              consecutiveAccessDenied: 0,
              consecutiveNetworkTransient: 0,
            )
            .delay,
        const Duration(minutes: 1),
      );
      expect(
        policy
            .evaluate(
              code: ComicDownloadFailureCode.rateLimited,
              consecutiveRateLimits: 2,
              consecutiveAccessDenied: 0,
              consecutiveNetworkTransient: 0,
            )
            .delay,
        const Duration(minutes: 3),
      );
      expect(
        policy
            .evaluate(
              code: ComicDownloadFailureCode.rateLimited,
              consecutiveRateLimits: 3,
              consecutiveAccessDenied: 0,
              consecutiveNetworkTransient: 0,
            )
            .delay,
        const Duration(minutes: 8),
      );
      expect(
        policy
            .evaluate(
              code: ComicDownloadFailureCode.rateLimited,
              consecutiveRateLimits: 4,
              consecutiveAccessDenied: 0,
              consecutiveNetworkTransient: 0,
            )
            .delay,
        const Duration(minutes: 15),
      );
      final exhausted = policy.evaluate(
        code: ComicDownloadFailureCode.rateLimited,
        consecutiveRateLimits: 5,
        consecutiveAccessDenied: 0,
        consecutiveNetworkTransient: 0,
      );
      expect(exhausted.shouldRetry, isFalse);
      expect(exhausted.pauseForRateLimitExhausted, isTrue);
    });

    test('accessDenied cools once then pauses on second hit', () {
      final first = policy.evaluate(
        code: ComicDownloadFailureCode.accessDenied,
        consecutiveRateLimits: 0,
        consecutiveAccessDenied: 1,
        consecutiveNetworkTransient: 0,
      );
      expect(first.shouldRetry, isTrue);
      expect(first.delay, const Duration(minutes: 5));

      final second = policy.evaluate(
        code: ComicDownloadFailureCode.accessDenied,
        consecutiveRateLimits: 0,
        consecutiveAccessDenied: 2,
        consecutiveNetworkTransient: 0,
      );
      expect(second.shouldRetry, isFalse);
      expect(second.pauseForAccessDenied, isTrue);
    });
  });

  group('AdaptiveComicDownloadGovernor', () {
    test('enforces tier interval and reflects pace tier updates', () async {
      var now = DateTime(2026, 11, 29, 9, 0, 0);
      final delays = <Duration>[];
      final governor = AdaptiveComicDownloadGovernor(
        initialTier: ComicDownloadPaceTier.steady,
        random: math.Random(1),
        nowProvider: () => now,
        delay: (duration) async {
          delays.add(duration);
          now = now.add(duration);
        },
      );

      await governor.waitForTurn();
      expect(delays, isEmpty);

      now = now.add(const Duration(seconds: 1));
      await governor.waitForTurn();
      expect(delays, hasLength(1));
      expect(delays.single.inMilliseconds, inInclusiveRange(2000, 4000));

      governor.paceTier = ComicDownloadPaceTier.gentle;
      await governor.waitForTurn();
      expect(delays, hasLength(2));
      expect(delays.last.inMilliseconds, inInclusiveRange(5000, 8000));
    });
  });
}
