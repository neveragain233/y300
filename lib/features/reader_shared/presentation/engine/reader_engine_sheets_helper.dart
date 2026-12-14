import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/eink/eink_hardware_page_keys.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/library_shared/presentation/reader/reader.dart';
import 'package:y300/features/reader_shared/domain/reader_preferences/reader_preferences.dart';
import 'package:y300/features/reader_shared/presentation/engine/reader_background_resolver.dart';
import 'package:y300/features/reader_shared/presentation/engine/reader_capability.dart';
import 'package:y300/features/reader_shared/presentation/engine/reader_display_settings_sheet.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/hardware_page_keys_provider.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/reader_fullscreen_provider.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/reader_preferences_provider.dart';
import 'package:y300/shared/widgets/adaptive_panel.dart';

/// Opens the image reader's display settings sheet with resolved canvas theme.
Future<void> showImageReaderDisplaySettingsSheet({
  required BuildContext context,
  required WidgetRef ref,
  required ReaderCapability capability,
  required bool supportsPagedPageTurnEffects,
  required bool hardwarePageKeysEnabled,
  required ValueChanged<ReaderModePreference> onModeChanged,
}) async {
  final preferences =
      ref.read(readerPreferencesControllerProvider).value ??
      ReaderPreferences.defaults();
  final controller = ref.read(readerPreferencesControllerProvider.notifier);
  final baseTheme = Theme.of(context);
  final canvasBackground = resolveReaderBackground(
    themeSurface: baseTheme.colorScheme.surface,
    background: preferences.background,
    readerMode: preferences.readerMode,
    pagedCanvasColor: capability.pagedCanvasColor,
    eInkMode: EInkModeScope.of(context),
  );
  final panelPalette = ReaderPanelPalette.fromCanvas(
    canvasBackground: canvasBackground,
    baseTheme: baseTheme,
  );
  final fullscreenEnabled =
      ref.read(readerFullscreenEnabledProvider).value ?? true;
  final keyDirectionMode =
      ref.read(hardwarePageKeyDirectionModeProvider).value ??
      HardwarePageKeyDirectionMode.fixed;
  await showAdaptivePanel<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: panelPalette.panelSurface,
    builder: (context) => ReaderDisplaySettingsSheet(
      preferences: preferences,
      backgroundNote: capability.pagedBackgroundSettingsNote,
      pagedCanvasColor: capability.pagedCanvasColor,
      onModeChanged: onModeChanged,
      onPageFitChanged: (value) => unawaited(controller.setPageFit(value)),
      onBackgroundChanged: (value) =>
          unawaited(controller.setBackground(value)),
      onPageSpacingPreview: controller.previewPageSpacing,
      onPageSpacingChanged: (value) =>
          unawaited(controller.setPageSpacing(value)),
      onShowPageIndicatorChanged: (value) =>
          unawaited(controller.setShowPageIndicator(value)),
      onPageEffectChanged: supportsPagedPageTurnEffects
          ? (value) => unawaited(controller.setPageEffect(value))
          : null,
      onPageSpeedChanged: supportsPagedPageTurnEffects
          ? (value) => unawaited(controller.setPageSpeed(value))
          : null,
      hardwarePageKeysEnabled: hardwarePageKeysEnabled,
      onHardwarePageKeysChanged: (value) => unawaited(
        ref.read(hardwarePageKeysEnabledProvider.notifier).setEnabled(value),
      ),
      hardwarePageKeyDirectionMode: keyDirectionMode,
      onHardwarePageKeyDirectionModeChanged: (value) => unawaited(
        ref.read(hardwarePageKeyDirectionModeProvider.notifier).setMode(value),
      ),
      fullscreenEnabled: fullscreenEnabled,
      onFullscreenChanged: (value) => unawaited(
        ref.read(readerFullscreenEnabledProvider.notifier).setEnabled(value),
      ),
      extraReadingSettings: capability.buildExtraReadingSettings(context),
    ),
  );
}

/// Opens the image reader's reading mode selector sheet.
Future<ReaderModePreference?> showImageReaderModeSheet({
  required BuildContext context,
  required WidgetRef ref,
  required ReaderCapability capability,
}) {
  final preferences =
      ref.read(readerPreferencesControllerProvider).value ??
      ReaderPreferences.defaults();
  final currentMode = preferences.readerMode;
  final baseTheme = Theme.of(context);
  final canvasBackground = resolveReaderBackground(
    themeSurface: baseTheme.colorScheme.surface,
    background: preferences.background,
    readerMode: currentMode,
    pagedCanvasColor: capability.pagedCanvasColor,
    eInkMode: EInkModeScope.of(context),
  );
  final panelPalette = ReaderPanelPalette.fromCanvas(
    canvasBackground: canvasBackground,
    baseTheme: baseTheme,
  );
  return showAdaptivePanel<ReaderModePreference>(
    context: context,
    backgroundColor: panelPalette.panelSurface,
    builder: (context) => ReaderModeSheet(
      currentMode: currentMode,
      canvasBackground: canvasBackground,
    ),
  );
}
