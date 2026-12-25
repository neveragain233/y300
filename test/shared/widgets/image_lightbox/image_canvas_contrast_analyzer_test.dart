import 'dart:io' as io;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y300/shared/widgets/image_lightbox/image_canvas_contrast_analyzer.dart';

Uint8List _fillRgba({
  required int width,
  required int height,
  required int r,
  required int g,
  required int b,
  required int a,
}) {
  final bytes = Uint8List(width * height * 4);
  final rp = (r * a / 255.0).round();
  final gp = (g * a / 255.0).round();
  final bp = (b * a / 255.0).round();
  for (var i = 0; i < bytes.length; i += 4) {
    bytes[i] = rp;
    bytes[i + 1] = gp;
    bytes[i + 2] = bp;
    bytes[i + 3] = a;
  }
  return bytes;
}

void _setPixel(
  Uint8List bytes, {
  required int width,
  required int x,
  required int y,
  required int r,
  required int g,
  required int b,
  required int a,
}) {
  final offset = (y * width + x) * 4;
  bytes[offset] = (r * a / 255.0).round();
  bytes[offset + 1] = (g * a / 255.0).round();
  bytes[offset + 2] = (b * a / 255.0).round();
  bytes[offset + 3] = a;
}

void main() {
  test('computeSampleSize handles small, normal, and extreme long images', () {
    expect(ImageCanvasContrastAnalyzer.computeSampleSize(32, 24), (
      width: 32,
      height: 24,
    ));
    expect(ImageCanvasContrastAnalyzer.computeSampleSize(600, 900), (
      width: 32,
      height: 48,
    ));
    expect(ImageCanvasContrastAnalyzer.computeSampleSize(200, 4000), (
      width: 16,
      height: 48,
    ));
    expect(ImageCanvasContrastAnalyzer.computeSampleSize(4000, 200), (
      width: 48,
      height: 16,
    ));
  });

  test('returns none for invalid buffer or opaque high-contrast image', () {
    final invalid = ImageCanvasContrastAnalyzer.analyzePremultipliedRgba(
      bytes: Uint8List(4),
      width: 4,
      height: 4,
      defaultCanvasColor: Colors.white,
    );
    expect(invalid.issue, ImageCanvasContrastIssue.none);
    expect(invalid.needsBackgroundToggle, isFalse);

    final darkOpaque = _fillRgba(
      width: 8,
      height: 8,
      r: 30,
      g: 30,
      b: 30,
      a: 255,
    );
    final report = ImageCanvasContrastAnalyzer.analyzePremultipliedRgba(
      bytes: darkOpaque,
      width: 8,
      height: 8,
      defaultCanvasColor: Colors.white,
    );
    expect(report.issue, ImageCanvasContrastIssue.none);
    expect(report.needsBackgroundToggle, isFalse);
  });

  test('detects white-bordered image on white canvas, not on black canvas', () {
    final bytes = _fillRgba(
      width: 10,
      height: 10,
      r: 255,
      g: 255,
      b: 255,
      a: 255,
    );
    for (var y = 2; y < 8; y++) {
      for (var x = 2; x < 8; x++) {
        _setPixel(bytes, width: 10, x: x, y: y, r: 20, g: 20, b: 20, a: 255);
      }
    }

    final onWhite = ImageCanvasContrastAnalyzer.analyzePremultipliedRgba(
      bytes: bytes,
      width: 10,
      height: 10,
      defaultCanvasColor: Colors.white,
    );
    expect(onWhite.issue, ImageCanvasContrastIssue.edgeBlendsWithCanvas);
    expect(onWhite.recommendedToggleColor, Colors.black);
    expect(onWhite.needsBackgroundToggle, isTrue);

    final onBlack = ImageCanvasContrastAnalyzer.analyzePremultipliedRgba(
      bytes: bytes,
      width: 10,
      height: 10,
      defaultCanvasColor: Colors.black,
    );
    expect(onBlack.issue, ImageCanvasContrastIssue.none);
  });

  test('detects black-bordered image on black canvas', () {
    final bytes = _fillRgba(width: 10, height: 10, r: 0, g: 0, b: 0, a: 255);
    for (var y = 2; y < 8; y++) {
      for (var x = 2; x < 8; x++) {
        _setPixel(bytes, width: 10, x: x, y: y, r: 240, g: 240, b: 240, a: 255);
      }
    }

    final onBlack = ImageCanvasContrastAnalyzer.analyzePremultipliedRgba(
      bytes: bytes,
      width: 10,
      height: 10,
      defaultCanvasColor: Colors.black,
    );
    expect(onBlack.issue, ImageCanvasContrastIssue.edgeBlendsWithCanvas);
    expect(onBlack.recommendedToggleColor, Colors.white);
  });

  test('detects transparent white ink on white canvas', () {
    final bytes = _fillRgba(width: 10, height: 10, r: 0, g: 0, b: 0, a: 0);
    for (var y = 3; y < 7; y++) {
      for (var x = 3; x < 7; x++) {
        _setPixel(bytes, width: 10, x: x, y: y, r: 255, g: 255, b: 255, a: 255);
      }
    }

    final report = ImageCanvasContrastAnalyzer.analyzePremultipliedRgba(
      bytes: bytes,
      width: 10,
      height: 10,
      defaultCanvasColor: Colors.white,
    );
    expect(report.issue, ImageCanvasContrastIssue.transparentLowContrast);
    expect(report.recommendedToggleColor, Colors.black);
  });

  test('detects transparent black ink on black canvas, not on white', () {
    final bytes = _fillRgba(width: 10, height: 10, r: 0, g: 0, b: 0, a: 0);
    for (var y = 3; y < 7; y++) {
      for (var x = 3; x < 7; x++) {
        _setPixel(bytes, width: 10, x: x, y: y, r: 0, g: 0, b: 0, a: 255);
      }
    }

    final onWhite = ImageCanvasContrastAnalyzer.analyzePremultipliedRgba(
      bytes: bytes,
      width: 10,
      height: 10,
      defaultCanvasColor: Colors.white,
    );
    expect(onWhite.issue, ImageCanvasContrastIssue.none);

    final onBlack = ImageCanvasContrastAnalyzer.analyzePremultipliedRgba(
      bytes: bytes,
      width: 10,
      height: 10,
      defaultCanvasColor: Colors.black,
    );
    expect(onBlack.issue, ImageCanvasContrastIssue.transparentLowContrast);
    expect(onBlack.recommendedToggleColor, Colors.white);
  });

  test('does not flag transparent mid-gray ink on white canvas', () {
    final bytes = _fillRgba(width: 10, height: 10, r: 0, g: 0, b: 0, a: 0);
    for (var y = 3; y < 7; y++) {
      for (var x = 3; x < 7; x++) {
        _setPixel(
          bytes,
          width: 10,
          x: x,
          y: y,
          r: 0x76,
          g: 0x76,
          b: 0x76,
          a: 255,
        );
      }
    }

    final report = ImageCanvasContrastAnalyzer.analyzePremultipliedRgba(
      bytes: bytes,
      width: 10,
      height: 10,
      defaultCanvasColor: Colors.white,
    );
    expect(report.issue, ImageCanvasContrastIssue.none);
  });

  test(
    'analyzeUiImage and analyzeLocalFile detect white border via engine',
    () async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 64, 96),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        const Rect.fromLTWH(16, 24, 32, 48),
        Paint()..color = const Color(0xFF222222),
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(64, 96);
      picture.dispose();

      final fromImage = await ImageCanvasContrastAnalyzer.analyzeUiImage(
        image,
        defaultCanvasColor: Colors.white,
      );
      expect(fromImage, isNotNull);
      expect(fromImage!.issue, ImageCanvasContrastIssue.edgeBlendsWithCanvas);

      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final dir = await io.Directory.systemTemp.createTemp(
        'y300_contrast_test_',
      );
      try {
        final file = io.File('${dir.path}/white.png');
        await file.writeAsBytes(Uint8List.sublistView(data!));
        final fromFile = await ImageCanvasContrastAnalyzer.analyzeLocalFile(
          file.path,
          defaultCanvasColor: Colors.white,
        );
        expect(fromFile, isNotNull);
        expect(fromFile!.issue, ImageCanvasContrastIssue.edgeBlendsWithCanvas);
      } finally {
        await dir.delete(recursive: true);
      }
    },
  );
}
