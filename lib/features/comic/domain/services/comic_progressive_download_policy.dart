import 'dart:async';
import 'dart:math' as math;

import 'package:y300/features/comic/domain/models/comic_download_queue_models.dart';
import 'package:y300/features/comic/domain/services/comic_download_execution.dart';

/// 漫画渐进下载的节奏档位。
enum ComicDownloadPaceTier {
  /// 稳妥（默认）：兼顾电纸书离线效率与原站风控容忍度。
  steady('steady'),

  /// 极缓：更长的单图间隔与批间休整，适合大批量后台挂机。
  gentle('gentle');

  const ComicDownloadPaceTier(this.storageValue);

  final String storageValue;

  static ComicDownloadPaceTier fromStorage(String? raw) {
    return switch (raw?.trim()) {
      'gentle' => ComicDownloadPaceTier.gentle,
      _ => ComicDownloadPaceTier.steady,
    };
  }
}

/// 单个档位对应的节流与批间休整参数。
final class ComicDownloadPaceConfig {
  const ComicDownloadPaceConfig({
    required this.imageMinInterval,
    required this.imageMaxJitter,
    required this.episodeRestBase,
    required this.episodeRestJitter,
    required this.batchImageLimit,
    required this.batchRestBase,
    required this.batchRestJitter,
  });

  final Duration imageMinInterval;
  final Duration imageMaxJitter;
  final Duration episodeRestBase;
  final Duration episodeRestJitter;
  final int batchImageLimit;
  final Duration batchRestBase;
  final Duration batchRestJitter;

  static const ComicDownloadPaceConfig steady = ComicDownloadPaceConfig(
    imageMinInterval: Duration(seconds: 3),
    imageMaxJitter: Duration(seconds: 2),
    episodeRestBase: Duration(seconds: 10),
    episodeRestJitter: Duration(seconds: 2),
    batchImageLimit: 40,
    batchRestBase: Duration(seconds: 50),
    batchRestJitter: Duration(seconds: 10),
  );

  static const ComicDownloadPaceConfig gentle = ComicDownloadPaceConfig(
    imageMinInterval: Duration(seconds: 5),
    imageMaxJitter: Duration(seconds: 3),
    episodeRestBase: Duration(seconds: 20),
    episodeRestJitter: Duration(seconds: 4),
    batchImageLimit: 25,
    batchRestBase: Duration(seconds: 90),
    batchRestJitter: Duration(seconds: 15),
  );

  static ComicDownloadPaceConfig forTier(ComicDownloadPaceTier tier) {
    return switch (tier) {
      ComicDownloadPaceTier.steady => steady,
      ComicDownloadPaceTier.gentle => gentle,
    };
  }

  Duration nextImageInterval(math.Random random) {
    final jitterMs = imageMaxJitter.inMilliseconds <= 0
        ? 0
        : random.nextInt(imageMaxJitter.inMilliseconds + 1);
    return imageMinInterval + Duration(milliseconds: jitterMs);
  }

  Duration nextEpisodeRest(math.Random random) {
    return _symmetricJitter(episodeRestBase, episodeRestJitter, random);
  }

  Duration nextBatchRest(math.Random random) {
    return _symmetricJitter(batchRestBase, batchRestJitter, random);
  }

  static Duration _symmetricJitter(
    Duration base,
    Duration jitter,
    math.Random random,
  ) {
    final maxMs = jitter.inMilliseconds;
    if (maxMs <= 0) {
      return base;
    }
    final offsetMs = random.nextInt(maxMs * 2 + 1) - maxMs;
    final totalMs = math.max(0, base.inMilliseconds + offsetMs);
    return Duration(milliseconds: totalMs);
  }
}

/// 遇风控限流、硬拒绝或瞬时网络故障时的退避决策。
final class ComicDownloadBackoffDecision {
  const ComicDownloadBackoffDecision({
    required this.shouldRetry,
    required this.delay,
    required this.pauseForAccessDenied,
    required this.pauseForRateLimitExhausted,
  });

  final bool shouldRetry;
  final Duration delay;
  final bool pauseForAccessDenied;
  final bool pauseForRateLimitExhausted;
}

/// 渐进下载的全局退避策略：只要触发限流或 WAF，整条队列立即刹车冷却。
final class ComicProgressiveBackoffPolicy {
  const ComicProgressiveBackoffPolicy({
    this.rateLimitDelays = const <Duration>[
      Duration(minutes: 1),
      Duration(minutes: 3),
      Duration(minutes: 8),
      Duration(minutes: 15),
    ],
    this.accessDeniedDelay = const Duration(minutes: 5),
    this.maxConsecutiveAccessDenied = 2,
    this.networkTransientDelays = const <Duration>[
      Duration(seconds: 15),
      Duration(seconds: 45),
      Duration(minutes: 2),
    ],
  });

  final List<Duration> rateLimitDelays;
  final Duration accessDeniedDelay;
  final int maxConsecutiveAccessDenied;
  final List<Duration> networkTransientDelays;

  ComicDownloadBackoffDecision evaluate({
    required ComicDownloadFailureCode code,
    required int consecutiveRateLimits,
    required int consecutiveAccessDenied,
    required int consecutiveNetworkTransient,
  }) {
    switch (code) {
      case ComicDownloadFailureCode.accessDenied:
        if (consecutiveAccessDenied >= maxConsecutiveAccessDenied) {
          return const ComicDownloadBackoffDecision(
            shouldRetry: false,
            delay: Duration.zero,
            pauseForAccessDenied: true,
            pauseForRateLimitExhausted: false,
          );
        }
        return ComicDownloadBackoffDecision(
          shouldRetry: true,
          delay: accessDeniedDelay,
          pauseForAccessDenied: false,
          pauseForRateLimitExhausted: false,
        );
      case ComicDownloadFailureCode.rateLimited:
        final index = consecutiveRateLimits - 1;
        if (index >= rateLimitDelays.length) {
          return const ComicDownloadBackoffDecision(
            shouldRetry: false,
            delay: Duration.zero,
            pauseForAccessDenied: false,
            pauseForRateLimitExhausted: true,
          );
        }
        return ComicDownloadBackoffDecision(
          shouldRetry: true,
          delay: rateLimitDelays[index],
          pauseForAccessDenied: false,
          pauseForRateLimitExhausted: false,
        );
      case ComicDownloadFailureCode.networkTransient:
        final index = consecutiveNetworkTransient - 1;
        if (index >= networkTransientDelays.length) {
          return const ComicDownloadBackoffDecision(
            shouldRetry: false,
            delay: Duration.zero,
            pauseForAccessDenied: false,
            pauseForRateLimitExhausted: false,
          );
        }
        return ComicDownloadBackoffDecision(
          shouldRetry: true,
          delay: networkTransientDelays[index],
          pauseForAccessDenied: false,
          pauseForRateLimitExhausted: false,
        );
      case ComicDownloadFailureCode.workUnavailable:
      case ComicDownloadFailureCode.episodeUnavailable:
      case ComicDownloadFailureCode.noImages:
      case ComicDownloadFailureCode.imageDownloadFailed:
      case ComicDownloadFailureCode.storageFailed:
      case ComicDownloadFailureCode.unknown:
        return const ComicDownloadBackoffDecision(
          shouldRetry: false,
          delay: Duration.zero,
          pauseForAccessDenied: false,
          pauseForRateLimitExhausted: false,
        );
    }
  }
}

/// 自适应渐进下载图片节流器：按档位施加带随机抖动的最小请求间隔。
final class AdaptiveComicDownloadGovernor
    implements ComicDownloadImageRequestGovernor {
  AdaptiveComicDownloadGovernor({
    ComicDownloadPaceTier initialTier = ComicDownloadPaceTier.steady,
    math.Random? random,
    DateTime Function()? nowProvider,
    Future<void> Function(Duration duration)? delay,
  }) : paceTier = initialTier,
       _random = random ?? math.Random(),
       _nowProvider = nowProvider ?? DateTime.now,
       _delay = delay ?? Future<void>.delayed;

  ComicDownloadPaceTier paceTier;
  final math.Random _random;
  final DateTime Function() _nowProvider;
  final Future<void> Function(Duration duration) _delay;

  DateTime? _lastStartedAt;
  Future<void> _tail = Future<void>.value();

  @override
  Future<void> waitForTurn() {
    final turn = _tail.then((_) => _waitForTurn());
    _tail = turn.catchError((_) {});
    return turn;
  }

  Future<void> _waitForTurn() async {
    final lastStartedAt = _lastStartedAt;
    if (lastStartedAt != null) {
      final interval = ComicDownloadPaceConfig.forTier(paceTier)
          .nextImageInterval(_random);
      final elapsed = _nowProvider().difference(lastStartedAt);
      final remaining = interval - elapsed;
      if (remaining > Duration.zero) {
        await _delay(remaining);
      }
    }
    _lastStartedAt = _nowProvider();
  }
}
