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

/// 按动作策略收起 overlay 菜单。
///
/// 默认动作会关闭菜单；模式轮询等需要连续操作的动作可以显式保留菜单。
List<ReaderToolbarAction> wrapReaderToolbarActionsWithMenuDismiss(
  List<ReaderToolbarAction> actions, {
  required VoidCallback onDismissMenu,
}) {
  void run(VoidCallback action, {required bool dismissMenu}) {
    if (dismissMenu) {
      onDismissMenu();
    }
    action();
  }

  return actions
      .map(
        (action) => switch (action) {
          // 锚定菜单动作只转发菜单元数据；开合期间覆盖层保持可见，选中后
          // 才按 dismissMenu 收起，来源按钮快照才有稳定的接续位置。
          ReaderToolbarMenuAction(:final entries) => ReaderToolbarMenuAction(
            id: action.id,
            icon: action.icon,
            label: action.label,
            enabled: action.enabled,
            dismissMenu: action.dismissMenu,
            entries: [
              for (final entry in entries)
                ReaderToolbarMenuEntry(
                  id: entry.id,
                  label: entry.label,
                  icon: entry.icon,
                  enabled: entry.enabled,
                  checked: entry.checked,
                  danger: entry.danger,
                  onSelected: () =>
                      run(entry.onSelected, dismissMenu: action.dismissMenu),
                ),
            ],
          ),
          _ => ReaderToolbarAction(
            id: action.id,
            icon: action.icon,
            label: action.label,
            enabled: action.enabled,
            dismissMenu: action.dismissMenu,
            onPressed: () =>
                run(action.onPressed, dismissMenu: action.dismissMenu),
          ),
        },
      )
      .toList(growable: false);
}
