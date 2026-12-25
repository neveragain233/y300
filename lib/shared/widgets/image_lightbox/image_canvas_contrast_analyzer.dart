import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 电子墨水屏默认画布下的图片对比度风险类型。
enum ImageCanvasContrastIssue {
  none,
  transparentLowContrast,
  edgeBlendsWithCanvas,
}

/// 单张图片相对默认画布的对比度检测结果。
@immutable
final class ImageCanvasContrastReport {
  const ImageCanvasContrastReport({
    required this.analyzedCanvasColor,
    required this.issue,
    required this.recommendedToggleColor,
    required this.transparentRatio,
    required this.lowContrastForegroundRatio,
    required this.edgeBlendRatio,
  });

  final Color analyzedCanvasColor;
  final ImageCanvasContrastIssue issue;
  final Color recommendedToggleColor;
  final double transparentRatio;
  final double lowContrastForegroundRatio;
  final double edgeBlendRatio;

  bool get needsBackgroundToggle => issue != ImageCanvasContrastIssue.none;
}

/// 检测图片与默认画布之间是否存在透明低对比前景或四边融底问题。
///
/// 仅在电子墨水屏模式下使用，采样规模控制在 48px 长边以内以保证低开销。
abstract final class ImageCanvasContrastAnalyzer {
  static const int maxSampleEdge = 48;
  static const int minSampleEdge = 16;

  /// 计算用于对比度分析的缩略采样尺寸；超长图保留至少 [minSampleEdge] 短边。
  static ({int width, int height}) computeSampleSize(int width, int height) {
    if (width <= 0 || height <= 0) {
      return (width: 0, height: 0);
    }
    if (width <= maxSampleEdge && height <= maxSampleEdge) {
      return (width: width, height: height);
    }
    final longEdge = math.max(width, height);
    final shortEdge = math.min(width, height);
    final scale = maxSampleEdge / longEdge;
    const scaledLong = maxSampleEdge;
    final scaledShort = (shortEdge * scale)
        .round()
        .clamp(math.min(shortEdge, minSampleEdge), maxSampleEdge)
        .toInt();
    if (width >= height) {
      return (width: scaledLong, height: scaledShort);
    }
    return (width: scaledShort, height: scaledLong);
  }

  /// 分析预乘 RGBA 字节流与 [defaultCanvasColor] 的对比度关系。
  static ImageCanvasContrastReport analyzePremultipliedRgba({
    required Uint8List bytes,
    required int width,
    required int height,
    required Color defaultCanvasColor,
  }) {
    final canvasLuma = defaultCanvasColor.computeLuminance();
    final canvasIsLight = canvasLuma >= 0.5;
    final recommendedToggleColor = canvasIsLight ? Colors.black : Colors.white;
    if (width <= 0 || height <= 0 || bytes.length < width * height * 4) {
      return ImageCanvasContrastReport(
        analyzedCanvasColor: defaultCanvasColor,
        issue: ImageCanvasContrastIssue.none,
        recommendedToggleColor: recommendedToggleColor,
        transparentRatio: 0,
        lowContrastForegroundRatio: 0,
        edgeBlendRatio: 0,
      );
    }

    final oppositeLuma = recommendedToggleColor.computeLuminance();
    final canvasR = defaultCanvasColor.r;
    final canvasG = defaultCanvasColor.g;
    final canvasB = defaultCanvasColor.b;

    final totalPixels = width * height;
    var transparentCount = 0;
    var meaningfulFgCount = 0;
    var lowContrastFgCount = 0;
    var perimeterCount = 0;
    var opaquePerimeterCount = 0;
    var blendedPerimeterCount = 0;

    for (var y = 0; y < height; y++) {
      final isTopOrBottom = y == 0 || y == height - 1;
      for (var x = 0; x < width; x++) {
        final offset = (y * width + x) * 4;
        final rP = bytes[offset] / 255.0;
        final gP = bytes[offset + 1] / 255.0;
        final bP = bytes[offset + 2] / 255.0;
        final aByte = bytes[offset + 3];
        final a = aByte / 255.0;

        if (aByte < 245) {
          transparentCount++;
        }

        if (aByte >= 32) {
          meaningfulFgCount++;
          // rawRgba 为预乘像素，衡量前景本色亮度前需先反预乘。
          final r = (rP / a).clamp(0.0, 1.0);
          final g = (gP / a).clamp(0.0, 1.0);
          final b = (bP / a).clamp(0.0, 1.0);
          final fgLuma = _relativeLuminance(r, g, b);
          final cDefault = _contrastRatio(fgLuma, canvasLuma);
          final cOpposite = _contrastRatio(fgLuma, oppositeLuma);
          if (cDefault < 2.2 && cOpposite > cDefault * 1.5) {
            lowContrastFgCount++;
          }
        }

        if (isTopOrBottom || x == 0 || x == width - 1) {
          perimeterCount++;
          // 仅统计不透明边界像素，避免透明贴纸四周透出画布时被误判为融底。
          if (aByte >= 245) {
            opaquePerimeterCount++;
            final invA = 1.0 - a;
            final compR = (rP + canvasR * invA).clamp(0.0, 1.0);
            final compG = (gP + canvasG * invA).clamp(0.0, 1.0);
            final compB = (bP + canvasB * invA).clamp(0.0, 1.0);
            if (_contrastRatio(
                  _relativeLuminance(compR, compG, compB),
                  canvasLuma,
                ) <
                1.18) {
              blendedPerimeterCount++;
            }
          }
        }
      }
    }

    final transparentRatio = transparentCount / totalPixels;
    final lowContrastFgRatio = meaningfulFgCount == 0
        ? 0.0
        : lowContrastFgCount / meaningfulFgCount;
    final edgeBlendRatio = opaquePerimeterCount == 0
        ? 0.0
        : blendedPerimeterCount / opaquePerimeterCount;

    final ImageCanvasContrastIssue issue;
    if (transparentRatio >= 0.05 &&
        meaningfulFgCount > 0 &&
        lowContrastFgRatio >= 0.25) {
      issue = ImageCanvasContrastIssue.transparentLowContrast;
    } else if (perimeterCount > 0 &&
        opaquePerimeterCount >= perimeterCount * 0.5 &&
        edgeBlendRatio >= 0.78) {
      issue = ImageCanvasContrastIssue.edgeBlendsWithCanvas;
    } else {
      issue = ImageCanvasContrastIssue.none;
    }

    return ImageCanvasContrastReport(
      analyzedCanvasColor: defaultCanvasColor,
      issue: issue,
      recommendedToggleColor: recommendedToggleColor,
      transparentRatio: transparentRatio,
      lowContrastForegroundRatio: lowContrastFgRatio,
      edgeBlendRatio: edgeBlendRatio,
    );
  }

  /// 从本地图片文件按缩略目标直接解码并执行对比度检测。
  static Future<ImageCanvasContrastReport?> analyzeLocalFile(
    String localPath, {
    required Color defaultCanvasColor,
  }) async {
    ui.ImmutableBuffer? buffer;
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    ui.Image? frameImage;
    try {
      buffer = await ui.ImmutableBuffer.fromFilePath(localPath);
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      final target = computeSampleSize(descriptor.width, descriptor.height);
      if (target.width <= 0 || target.height <= 0) {
        return null;
      }
      codec = await descriptor.instantiateCodec(
        targetWidth: target.width,
        targetHeight: target.height,
      );
      final frame = await codec.getNextFrame();
      frameImage = frame.image;
      final byteData = await frameImage.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) {
        return null;
      }
      return analyzePremultipliedRgba(
        bytes: byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        width: frameImage.width,
        height: frameImage.height,
        defaultCanvasColor: defaultCanvasColor,
      );
    } catch (_) {
      return null;
    } finally {
      frameImage?.dispose();
      codec?.dispose();
      descriptor?.dispose();
      buffer?.dispose();
    }
  }

  /// 对已解码的 [ui.Image] 进行缩略重绘采样并执行对比度检测。
  static Future<ImageCanvasContrastReport?> analyzeUiImage(
    ui.Image image, {
    required Color defaultCanvasColor,
  }) async {
    final owned = image.clone();
    ui.Picture? picture;
    ui.Image? sampled;
    try {
      final target = computeSampleSize(owned.width, owned.height);
      if (target.width <= 0 || target.height <= 0) {
        return null;
      }
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        owned,
        Rect.fromLTWH(0, 0, owned.width.toDouble(), owned.height.toDouble()),
        Rect.fromLTWH(0, 0, target.width.toDouble(), target.height.toDouble()),
        Paint()..filterQuality = FilterQuality.low,
      );
      picture = recorder.endRecording();
      sampled = await picture.toImage(target.width, target.height);
      final byteData = await sampled.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) {
        return null;
      }
      return analyzePremultipliedRgba(
        bytes: byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        width: sampled.width,
        height: sampled.height,
        defaultCanvasColor: defaultCanvasColor,
      );
    } catch (_) {
      return null;
    } finally {
      sampled?.dispose();
      picture?.dispose();
      owned.dispose();
    }
  }

  static double _relativeLuminance(double r, double g, double b) {
    return 0.2126 * _linearizeChannel(r) +
        0.7152 * _linearizeChannel(g) +
        0.0722 * _linearizeChannel(b);
  }

  static double _linearizeChannel(double c) {
    if (c <= 0.03928) {
      return c / 12.92;
    }
    return math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  static double _contrastRatio(double l1, double l2) {
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }
}

final class _ContrastCacheEntry {
  const _ContrastCacheEntry({
    required this.identity,
    required this.canvasColor,
    required this.report,
  });

  final String identity;
  final Color canvasColor;
  final ImageCanvasContrastReport report;
}

/// 单次灯箱会话内的对比度检测缓存与 single-flight 代次控制器。
final class ImageLightboxContrastCache {
  ImageLightboxContrastCache({required this.onChanged});

  final VoidCallback onChanged;
  final Map<int, _ContrastCacheEntry> _entries = <int, _ContrastCacheEntry>{};
  final Set<(int, String, Color)> _inFlight = <(int, String, Color)>{};
  int _generation = 0;
  bool _disposed = false;

  ImageCanvasContrastReport? reportFor(int index) => _entries[index]?.report;

  void analyzeLocalFile({
    required int index,
    required String localPath,
    required Color defaultCanvasColor,
  }) {
    final trimmed = localPath.trim();
    if (_disposed || trimmed.isEmpty) return;
    final key = (index, trimmed, defaultCanvasColor);
    if (_isCachedOrInFlight(key)) return;
    final generation = _generation;
    _inFlight.add(key);
    unawaited(
      ImageCanvasContrastAnalyzer.analyzeLocalFile(
        trimmed,
        defaultCanvasColor: defaultCanvasColor,
      ).then((report) {
        _finish(key, generation, report);
      }),
    );
  }

  void analyzeUiImage({
    required int index,
    required String identity,
    required ui.Image image,
    required Color defaultCanvasColor,
  }) {
    if (_disposed || identity.isEmpty) return;
    final key = (index, identity, defaultCanvasColor);
    if (_isCachedOrInFlight(key)) return;
    final generation = _generation;
    final cloned = image.clone();
    _inFlight.add(key);
    unawaited(
      ImageCanvasContrastAnalyzer.analyzeUiImage(
        cloned,
        defaultCanvasColor: defaultCanvasColor,
      ).whenComplete(cloned.dispose).then((report) {
        _finish(key, generation, report);
      }),
    );
  }

  bool _isCachedOrInFlight((int, String, Color) key) {
    final (index, identity, canvasColor) = key;
    final existing = _entries[index];
    if (existing != null &&
        existing.identity == identity &&
        existing.canvasColor == canvasColor) {
      return true;
    }
    return _inFlight.contains(key);
  }

  void _finish(
    (int, String, Color) key,
    int generation,
    ImageCanvasContrastReport? report,
  ) {
    _inFlight.remove(key);
    if (_disposed || generation != _generation || report == null) {
      return;
    }
    final (index, identity, canvasColor) = key;
    final existing = _entries[index];
    if (existing != null &&
        existing.identity == identity &&
        existing.canvasColor == canvasColor) {
      return;
    }
    _entries[index] = _ContrastCacheEntry(
      identity: identity,
      canvasColor: canvasColor,
      report: report,
    );
    onChanged();
  }

  void reset() {
    _generation++;
    _entries.clear();
    _inFlight.clear();
  }

  void dispose() {
    _disposed = true;
    _generation++;
    _entries.clear();
    _inFlight.clear();
  }
}
