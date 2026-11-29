import 'dart:math' as math;

/// 已挂载楼层在当前内容滚动坐标系下的几何范围。
final class ThreadViewportFloorBox {
  const ThreadViewportFloorBox({
    required this.pid,
    required this.top,
    required this.bottom,
  });

  final String pid;
  final double top;
  final double bottom;

  double get height => math.max(0.0, bottom - top);
}

/// 已挂载可读图片在当前内容滚动坐标系下的几何范围。
final class ThreadViewportImageBox {
  const ThreadViewportImageBox({
    required this.postId,
    required this.index,
    required this.top,
    required this.bottom,
  });

  final String postId;
  final int index;
  final double top;
  final double bottom;

  double get height => math.max(0.0, bottom - top);
}

/// 当前阅读视口的设备几何画像。
final class ThreadViewportDeviceProfile {
  const ThreadViewportDeviceProfile({
    required this.viewportWidth,
    required this.effectiveViewportHeight,
    required this.isSquareishEInk7Inch,
  });

  final double viewportWidth;
  final double effectiveViewportHeight;
  final bool isSquareishEInk7Inch;

  /// 根据物理短边（若有）与有效阅读区宽高比判定是否为 7 寸偏方正墨水屏。
  factory ThreadViewportDeviceProfile.detect({
    required double viewportWidth,
    required double effectiveViewportHeight,
    double? shortestSideInches,
  }) {
    final aspect = viewportWidth > 0 && effectiveViewportHeight > 0
        ? effectiveViewportHeight / viewportWidth
        : 2.0;
    final largeScreen = shortestSideInches != null
        ? shortestSideInches >= 3.5
        : math.min(viewportWidth, effectiveViewportHeight) >= 420;
    return ThreadViewportDeviceProfile(
      viewportWidth: viewportWidth,
      effectiveViewportHeight: effectiveViewportHeight,
      isSquareishEInk7Inch: largeScreen && aspect <= 1.35,
    );
  }
}

/// 帖子页整屏翻页的纯逻辑步长规划器。
///
/// 保持整屏推进（不退化为逐楼点击），同时：
/// 1. 扣除顶部吸顶栏与底部悬浮栏后的真实有效阅读高度作为步长基准；
/// 2. 在遇到长图时按设备形态选定保护重叠带，均匀拆成最少屏数，齐顶进、齐底出；
/// 3. 单屏可完整放下的图片避免腰斩；
/// 4. 在落点紧邻楼头或当前屏底部已露出新楼头时温和吸附楼头。
final class ThreadViewportPageStepPlanner {
  const ThreadViewportPageStepPlanner();

  static const double _edgeEpsilon = 2.0;
  static const double _sliceMargin = 4.0;

  double? planNextOffset({
    required double currentPixels,
    required double minExtent,
    required double maxExtent,
    required bool forward,
    required ThreadViewportDeviceProfile device,
    required List<ThreadViewportFloorBox> floors,
    required List<ThreadViewportImageBox> images,
  }) {
    final v = device.effectiveViewportHeight;
    if (!v.isFinite || v <= 0 || !currentPixels.isFinite) {
      return null;
    }

    final textOverlap = device.isSquareishEInk7Inch
        ? (v * 0.10).clamp(36.0, 72.0)
        : (v * 0.08).clamp(28.0, 56.0);
    final baseStep = (v - textOverlap).clamp(120.0, v);
    final imageOverlapRatio = device.isSquareishEInk7Inch ? 0.14 : 0.09;
    final tallImageTolerance = device.isSquareishEInk7Inch
        ? v * 0.06
        : v * 0.04;

    final rawTarget = (currentPixels + (forward ? baseStep : -baseStep))
        .clamp(minExtent, maxExtent)
        .toDouble();

    bool isValidStep(double candidate) {
      if (!candidate.isFinite) return false;
      return forward
          ? candidate > currentPixels + 0.5
          : candidate < currentPixels - 0.5;
    }

    double clamp(double value) => value.clamp(minExtent, maxExtent).toDouble();

    // 1. 长图均匀分段与单屏保图优先级高于普通楼头吸附。
    for (final image in (forward ? images : images.reversed)) {
      final h = image.height;
      if (h <= 0) continue;
      final isTall = h > v + tallImageTolerance;
      if (isTall) {
        final stops = _tallImageStops(
          top: image.top,
          bottom: image.bottom,
          viewportHeight: v,
          overlapRatio: imageOverlapRatio,
          minExtent: minExtent,
          maxExtent: maxExtent,
        );
        if (stops.isEmpty) continue;
        final firstStop = stops.first;
        final lastStop = stops.last;
        if (forward) {
          if (currentPixels >= image.top - _edgeEpsilon &&
              currentPixels < lastStop - _edgeEpsilon) {
            for (final stop in stops) {
              if (stop > currentPixels + _edgeEpsilon && isValidStep(stop)) {
                return stop;
              }
            }
          }
          if (currentPixels < image.top - _edgeEpsilon &&
              image.top < currentPixels + v - _sliceMargin) {
            final exposed = currentPixels + v - image.top;
            if ((rawTarget > image.top + _sliceMargin || exposed < v * 0.35) &&
                isValidStep(firstStop)) {
              return firstStop;
            }
          }
        } else {
          if (currentPixels <= lastStop + _edgeEpsilon &&
              currentPixels > image.top + _edgeEpsilon) {
            for (final stop in stops.reversed) {
              if (stop < currentPixels - _edgeEpsilon && isValidStep(stop)) {
                return stop;
              }
            }
          }
          if (currentPixels > lastStop + _edgeEpsilon &&
              image.bottom > currentPixels + _sliceMargin) {
            if (rawTarget < lastStop - _sliceMargin && isValidStep(lastStop)) {
              return lastStop;
            }
          }
        }
      } else {
        if (forward) {
          final cutByBottom =
              image.top < currentPixels + v - _sliceMargin &&
              image.bottom > currentPixels + v + _sliceMargin;
          if (cutByBottom && isValidStep(clamp(image.top))) {
            return clamp(image.top);
          }
          if (rawTarget > image.top + _sliceMargin &&
              rawTarget < image.bottom - _sliceMargin &&
              isValidStep(clamp(image.top))) {
            return clamp(image.top);
          }
        } else {
          if (rawTarget > image.top + _sliceMargin &&
              rawTarget < image.bottom - _sliceMargin) {
            final alignBottom = clamp(image.bottom - v);
            if (isValidStep(alignBottom)) {
              return alignBottom;
            }
            final alignTop = clamp(image.top);
            if (isValidStep(alignTop)) {
              return alignTop;
            }
          }
        }
      }
    }

    // 2. 楼层边界温和吸附：仅在底部露出新楼头或落点紧邻楼头时对齐。
    if (forward) {
      for (final floor in floors) {
        final top = clamp(floor.top);
        if (top >= currentPixels + v * 0.35 &&
            top < currentPixels + v - _sliceMargin &&
            floor.bottom > currentPixels + v + _sliceMargin &&
            isValidStep(top)) {
          return top;
        }
      }
      final snapBand = v * 0.18;
      for (final floor in floors) {
        final top = clamp(floor.top);
        if ((top - rawTarget).abs() <= snapBand &&
            top <= currentPixels + v &&
            isValidStep(top)) {
          return top;
        }
      }
    } else {
      final snapBand = v * 0.18;
      for (final floor in floors.reversed) {
        final top = clamp(floor.top);
        if ((top - rawTarget).abs() <= snapBand && isValidStep(top)) {
          return top;
        }
      }
    }

    return isValidStep(rawTarget) ? rawTarget : null;
  }

  List<double> _tallImageStops({
    required double top,
    required double bottom,
    required double viewportHeight,
    required double overlapRatio,
    required double minExtent,
    required double maxExtent,
  }) {
    final height = bottom - top;
    if (height <= viewportHeight) {
      return <double>[top.clamp(minExtent, maxExtent).toDouble()];
    }
    final overlap = viewportHeight * overlapRatio;
    final stride = math.max(1.0, viewportHeight - overlap);
    final screens = math.max(2, ((height - overlap) / stride).ceil());
    final span = height - viewportHeight;
    return List<double>.generate(screens, (index) {
      final offset = top + (index / (screens - 1)) * span;
      return offset.clamp(minExtent, maxExtent).toDouble();
    }, growable: false);
  }
}
