import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:y300/app/theme/app_system_ui.dart';
import 'package:y300/app/theme/app_theme.dart';
import 'package:y300/app/theme/app_theme_family.dart';

/// 图片查看器（灯箱、封面原图页等）在不同显示模式下的表面与配色契约。
///
/// 非电子墨水屏维持纯黑沉浸底色与暗色配色；电子墨水屏跟随当前主题或指定
/// 画布极性，保留纯灰阶高对比描边体系，避免固定黑底造成整屏反相闪烁。
@immutable
final class ImageViewerSurfaceTheme {
  const ImageViewerSurfaceTheme({
    required this.eInkMode,
    required this.backdropColor,
    required this.backdropBrightness,
    required this.transparentTheme,
    required this.opaqueTheme,
    required this.systemOverlayStyle,
    required this.loadingIndicatorColor,
    required this.hudPillBaseColor,
  });

  factory ImageViewerSurfaceTheme.resolve({
    required ThemeData baseTheme,
    required bool eInkMode,
    Color? eInkCanvasBackground,
  }) {
    if (!eInkMode) {
      final darkScheme = ColorScheme.fromSeed(
        seedColor: baseTheme.colorScheme.primary,
        brightness: Brightness.dark,
      );
      final resolvedBase = baseTheme.copyWith(colorScheme: darkScheme);
      return ImageViewerSurfaceTheme(
        eInkMode: false,
        backdropColor: Colors.black,
        backdropBrightness: Brightness.dark,
        transparentTheme: resolvedBase.copyWith(
          scaffoldBackgroundColor: Colors.transparent,
        ),
        opaqueTheme: resolvedBase.copyWith(
          scaffoldBackgroundColor: Colors.black,
          navigationBarTheme: resolvedBase.navigationBarTheme.copyWith(
            backgroundColor: Colors.black,
          ),
        ),
        systemOverlayStyle: AppSystemUi.onSurfaces(
          top: Colors.black,
          bottom: Colors.black,
        ),
        loadingIndicatorColor: Colors.white,
        hudPillBaseColor: darkScheme.surfaceContainerHigh,
      );
    }

    final backdropColor =
        eInkCanvasBackground ?? baseTheme.scaffoldBackgroundColor;
    final backdropBrightness = ThemeData.estimateBrightnessForColor(
      backdropColor,
    );
    final canReuseBase =
        baseTheme.colorScheme.shadow == Colors.transparent &&
        baseTheme.brightness == backdropBrightness;
    final ThemeData resolvedBase;
    if (canReuseBase) {
      resolvedBase = baseTheme;
    } else {
      final eInkTheme = AppTheme.build(
        family: AppThemeFamily.warmPaper,
        brightness: backdropBrightness,
        eInkMode: true,
      );
      resolvedBase = eInkTheme.copyWith(
        textTheme: baseTheme.textTheme.apply(
          bodyColor: eInkTheme.colorScheme.onSurface,
          displayColor: eInkTheme.colorScheme.onSurface,
        ),
      );
    }

    return ImageViewerSurfaceTheme(
      eInkMode: true,
      backdropColor: backdropColor,
      backdropBrightness: backdropBrightness,
      transparentTheme: resolvedBase.copyWith(
        scaffoldBackgroundColor: Colors.transparent,
      ),
      opaqueTheme: resolvedBase.copyWith(
        scaffoldBackgroundColor: backdropColor,
        navigationBarTheme: resolvedBase.navigationBarTheme.copyWith(
          backgroundColor: backdropColor,
        ),
      ),
      systemOverlayStyle: AppSystemUi.onSurfaces(
        top: backdropColor,
        bottom: backdropColor,
      ),
      loadingIndicatorColor: backdropBrightness == Brightness.dark
          ? Colors.white
          : resolvedBase.colorScheme.onSurface,
      hudPillBaseColor: resolvedBase.colorScheme.surface,
    );
  }

  final bool eInkMode;
  final Color backdropColor;
  final Brightness backdropBrightness;
  final ThemeData transparentTheme;
  final ThemeData opaqueTheme;
  final SystemUiOverlayStyle systemOverlayStyle;
  final Color loadingIndicatorColor;
  final Color hudPillBaseColor;
}
