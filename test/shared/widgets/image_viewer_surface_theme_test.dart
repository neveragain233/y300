import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/app/theme/app_theme_family.dart';
import 'package:y300/shared/widgets/image_viewer_surface_theme.dart';

void main() {
  test(
    'non-eInk keeps black backdrop, dark scheme, and light status icons',
    () {
      for (final base in [AppTheme.light(), AppTheme.dark()]) {
        final resolved = ImageViewerSurfaceTheme.resolve(
          baseTheme: base,
          eInkMode: false,
          eInkCanvasBackground: Colors.white,
        );

        expect(resolved.eInkMode, isFalse);
        expect(resolved.backdropColor, Colors.black);
        expect(resolved.backdropBrightness, Brightness.dark);
        expect(
          resolved.transparentTheme.colorScheme.brightness,
          Brightness.dark,
        );
        expect(
          resolved.transparentTheme.scaffoldBackgroundColor,
          Colors.transparent,
        );
        expect(resolved.opaqueTheme.scaffoldBackgroundColor, Colors.black);
        expect(
          resolved.opaqueTheme.navigationBarTheme.backgroundColor,
          Colors.black,
        );
        expect(
          resolved.systemOverlayStyle.statusBarIconBrightness,
          Brightness.light,
        );
        expect(resolved.loadingIndicatorColor, Colors.white);
      }
    },
  );

  test(
    'eInk light reuses grayscale theme with white backdrop and dark icons',
    () {
      final base = AppTheme.build(
        family: AppThemeFamily.warmPaper,
        brightness: Brightness.light,
        eInkMode: true,
      );
      final resolved = ImageViewerSurfaceTheme.resolve(
        baseTheme: base,
        eInkMode: true,
      );

      expect(resolved.eInkMode, isTrue);
      expect(resolved.backdropColor, const Color(0xFFFFFFFF));
      expect(resolved.backdropBrightness, Brightness.light);
      expect(resolved.transparentTheme.colorScheme.shadow, Colors.transparent);
      expect(resolved.transparentTheme.colorScheme, equals(base.colorScheme));
      expect(
        resolved.opaqueTheme.scaffoldBackgroundColor,
        const Color(0xFFFFFFFF),
      );
      expect(
        resolved.systemOverlayStyle.statusBarIconBrightness,
        Brightness.dark,
      );
      expect(
        resolved.systemOverlayStyle.systemNavigationBarIconBrightness,
        Brightness.dark,
      );
      expect(resolved.loadingIndicatorColor, base.colorScheme.onSurface);
      expect(resolved.hudPillBaseColor, base.colorScheme.surface);
    },
  );

  test('eInk dark uses black backdrop and light status icons', () {
    final base = AppTheme.build(
      family: AppThemeFamily.warmPaper,
      brightness: Brightness.dark,
      eInkMode: true,
    );
    final resolved = ImageViewerSurfaceTheme.resolve(
      baseTheme: base,
      eInkMode: true,
    );

    expect(resolved.backdropColor, const Color(0xFF000000));
    expect(resolved.backdropBrightness, Brightness.dark);
    expect(resolved.transparentTheme.colorScheme.shadow, Colors.transparent);
    expect(
      resolved.opaqueTheme.scaffoldBackgroundColor,
      const Color(0xFF000000),
    );
    expect(
      resolved.systemOverlayStyle.statusBarIconBrightness,
      Brightness.light,
    );
    expect(resolved.loadingIndicatorColor, Colors.white);
  });

  test('eInk canvas override flips polarity while staying pure grayscale', () {
    final lightEInk = AppTheme.build(
      family: AppThemeFamily.warmPaper,
      brightness: Brightness.light,
      eInkMode: true,
    );
    final darkOverride = ImageViewerSurfaceTheme.resolve(
      baseTheme: lightEInk,
      eInkMode: true,
      eInkCanvasBackground: const Color(0xFF222222),
    );
    expect(darkOverride.backdropColor, const Color(0xFF222222));
    expect(darkOverride.backdropBrightness, Brightness.dark);
    expect(
      darkOverride.transparentTheme.colorScheme.brightness,
      Brightness.dark,
    );
    expect(
      darkOverride.transparentTheme.colorScheme.shadow,
      Colors.transparent,
    );
    expect(
      darkOverride.systemOverlayStyle.statusBarIconBrightness,
      Brightness.light,
    );
    expect(darkOverride.loadingIndicatorColor, Colors.white);

    final darkEInk = AppTheme.build(
      family: AppThemeFamily.warmPaper,
      brightness: Brightness.dark,
      eInkMode: true,
    );
    final lightOverride = ImageViewerSurfaceTheme.resolve(
      baseTheme: darkEInk,
      eInkMode: true,
      eInkCanvasBackground: Colors.white,
    );
    expect(lightOverride.backdropColor, Colors.white);
    expect(lightOverride.backdropBrightness, Brightness.light);
    expect(
      lightOverride.transparentTheme.colorScheme.brightness,
      Brightness.light,
    );
    expect(
      lightOverride.transparentTheme.colorScheme.shadow,
      Colors.transparent,
    );
    expect(
      lightOverride.systemOverlayStyle.statusBarIconBrightness,
      Brightness.dark,
    );
    expect(lightOverride.loadingIndicatorColor, Colors.black);
  });
}
