import 'package:flutter/material.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/library_shared/presentation/reader/reader.dart';
import 'package:y300/features/reader_shared/domain/continuous_image/continuous_image.dart';
import 'package:y300/features/reader_shared/domain/reader_preferences/reader_preferences.dart';
import 'package:y300/features/reader_shared/presentation/continuous_image/continuous_image_reader_view.dart';
import 'package:y300/features/reader_shared/presentation/engine/reader_background_resolver.dart';
import 'package:y300/features/reader_shared/presentation/engine/reader_capability.dart';
import 'package:y300/shared/widgets/app_prism_theme.dart';

/// 计算预解码与显示期待尺寸，保证墨水屏收窄适配后不按原宽多解像素。
Size computeExpectedReaderImageDisplaySize(
  Size mediaSize,
  ReaderPreferences preferences, {
  required bool paged,
  required ReaderPageFitPreference fit,
  double? aspectRatio,
}) {
  if (!paged) {
    return mediaSize;
  }
  final inset = preferences.pageSpacing.clamp(0.0, 48.0).toDouble() * 2;
  final viewport = Size(
    (mediaSize.width - inset).clamp(1.0, double.infinity).toDouble(),
    (mediaSize.height - inset).clamp(1.0, double.infinity).toDouble(),
  );
  final ratio = aspectRatio;
  if (ratio == null || !ratio.isFinite || ratio <= 0) {
    return viewport;
  }
  switch (fit) {
    case ReaderPageFitPreference.fitWidth:
      return Size(viewport.width, viewport.width / ratio);
    case ReaderPageFitPreference.fitHeight:
      return Size(viewport.height * ratio, viewport.height);
    case ReaderPageFitPreference.contain:
      return applyBoxFit(BoxFit.contain, Size(ratio, 1), viewport).destination;
  }
}

/// 安全记录阅读器连续图像诊断事件，避免诊断异常影响阅读交互或缓存。
void recordImageReaderDiagnostic({
  required ReaderCapability capability,
  required ReaderModePreference diagnosticMode,
  required int lastKnownIndex,
  required ContinuousImageDiagnosticEventType type,
  String? ownerId,
  String? itemId,
  int? index,
  String? source,
  ReaderModePreference? mode,
  int? generation,
  int? targetIndex,
  String? status,
  String? result,
  String? preloadKind,
  bool? applied,
  int? elapsedMs,
  double? correctionDelta,
  String message = '',
}) {
  final recorder = capability.diagnosticRecorder;
  if (!recorder.enabled) {
    return;
  }
  final content = capability.content;
  final logicalIndex = index ?? lastKnownIndex;
  final resolvedItemId =
      itemId ??
      (logicalIndex >= 0 && logicalIndex < content.items.length
          ? content.items[logicalIndex].id
          : '-');
  try {
    recorder.recordContinuousImage(
      ContinuousImageDiagnosticEvent(
        time: DateTime.now(),
        type: type,
        itemId: resolvedItemId,
        ownerId: ownerId ?? content.ownerId,
        index: logicalIndex,
        source: source,
        readerKind: capability.readerKind.name,
        mode: (mode ?? diagnosticMode).name,
        generation: generation,
        targetIndex: targetIndex,
        status: status,
        result: result,
        preloadKind: preloadKind,
        applied: applied,
        elapsedMs: elapsedMs,
        correctionDelta: correctionDelta,
        message: message,
      ),
    );
  } catch (_) {
    // Diagnostics must never alter reader interaction or cache behavior.
  }
}

/// 按阅读画布与夜间模式为尾页组件注入与正文一致的局部主题。
Widget wrapReaderTailWithTheme(
  BuildContext context, {
  required Color background,
  required ReaderPreferences preferences,
  required ContinuousImageReaderMode mode,
  required Color? pagedCanvasColor,
  required WidgetBuilder builder,
}) {
  final effective = effectiveReaderBackgroundPreference(
    preferences.background,
    eInkMode: EInkModeScope.of(context),
  );
  final hasPagedCanvasOverride =
      mode == ContinuousImageReaderMode.horizontal && pagedCanvasColor != null;
  if (effective == ReaderBackgroundPreference.followTheme &&
      !hasPagedCanvasOverride) {
    return builder(context);
  }
  final baseTheme = Theme.of(context);
  final palette = ReaderPanelPalette.fromCanvas(
    canvasBackground: background,
    baseTheme: baseTheme,
  );
  return Theme(
    data: palette.applyToReaderContentTheme(baseTheme),
    child: AppPrismTheme(child: Builder(builder: builder)),
  );
}

/// 构建阅读器底部常驻状态栏。
Widget buildReaderPersistentFooter(
  BuildContext context, {
  required ReaderTitleSpec titleSpec,
  required String trailing,
  required Color background,
}) {
  final variant = EInkModeScope.of(context)
      ? ReaderReadingStatusBarVariant.eInk
      : ReaderReadingStatusBarVariant.standard;
  final isDark =
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
  final foreground = isDark
      ? Colors.white.withValues(alpha: 0.68)
      : Colors.black.withValues(alpha: 0.58);
  final progressForeground = isDark
      ? Colors.white.withValues(alpha: 0.88)
      : Colors.black.withValues(alpha: 0.80);
  final leading = titleSpec.title.trim();
  final title = titleSpec.subtitle.trim();
  final semanticsLabel = [
    if (leading.isNotEmpty) leading,
    if (title.isNotEmpty) title,
    trailing,
  ].join('，');
  return ReaderReadingStatusBar(
    status: ReaderReadingStatus(
      leading: leading,
      title: title,
      trailing: trailing,
      semanticsLabel: semanticsLabel,
    ),
    background: background,
    foreground: foreground,
    progressForeground: progressForeground,
    variant: variant,
  );
}
