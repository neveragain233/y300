import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/press_region.dart' as prism_press;
import 'package:y300/app/settings/app_appearance_controller.dart';
import 'package:y300/app/settings/app_appearance_settings.dart';
import 'package:y300/core/eink/eink_hardware_page_keys.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/hardware_page_keys_provider.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_grouped_list.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
import 'package:y300/shared/widgets/app_popup_menu.dart';
import 'package:y300/shared/widgets/app_prism_theme.dart';
import 'package:y300/shared/widgets/app_select_menu.dart';
import 'package:y300/shared/widgets/app_switch_row.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';

/// 墨水屏独立设置页：集中管理墨水屏模式、角标翻页按钮、边缘点击、纵向轻划与硬件键翻页。
class EInkSettingsPage extends ConsumerWidget {
  const EInkSettingsPage({super.key});

  static const String routeName = '/more/settings/eink';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings =
        ref.watch(appAppearanceControllerProvider).asData?.value ??
        AppAppearanceSettings.defaults();
    final hardwareKeysAsync = ref.watch(hardwarePageKeysEnabledProvider);
    final keyDirectionAsync = ref.watch(hardwarePageKeyDirectionModeProvider);
    final keyDirectionMode =
        keyDirectionAsync.value ?? HardwarePageKeyDirectionMode.fixed;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final eInkMode = settings.eInkMode;

    Future<void> commitAppearance(Future<void> Function() action) async {
      try {
        await action();
      } catch (error) {
        if (!context.mounted) return;
        showTransientSnackBar(context, l10n.moreThemeSaveFailed('$error'));
      }
    }

    Future<void> commitHardwareKeys(bool enabled) async {
      try {
        await ref
            .read(hardwarePageKeysEnabledProvider.notifier)
            .setEnabled(enabled);
      } catch (_) {
        if (!context.mounted) return;
        showTransientSnackBar(context, l10n.threadControlsSaveFailed);
      }
    }

    Future<void> commitHardwareKeyDirection(
      HardwarePageKeyDirectionMode mode,
    ) async {
      try {
        await ref
            .read(hardwarePageKeyDirectionModeProvider.notifier)
            .setMode(mode);
      } catch (_) {
        if (!context.mounted) return;
        showTransientSnackBar(context, l10n.threadControlsSaveFailed);
      }
    }

    return Scaffold(
      key: const Key('eink-settings-page'),
      appBar: AppPageAppBar(title: l10n.appearanceEInkSectionTitle),
      body: EInkScrollPager(
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                key: const Key('eink-settings-list'),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  AppGroupedSection(
                    margin: const EdgeInsets.only(bottom: 16),
                    children: [
                      AppSwitchRow(
                        key: const Key('appearance-eink-mode-switch'),
                        title: l10n.appearanceEInkModeTitle,
                        subtitle: l10n.appearanceEInkModeSubtitle,
                        value: eInkMode,
                        onChanged: (enabled) => commitAppearance(
                          () => ref
                              .read(appAppearanceControllerProvider.notifier)
                              .setEInkMode(enabled),
                        ),
                      ),
                    ],
                  ),
                  AppGroupedSection(
                    title: l10n.eInkPagingSectionTitle,
                    margin: const EdgeInsets.only(bottom: 12),
                    children: [
                      AppSwitchRow(
                        key: const Key('eink-corner-buttons-switch'),
                        title: l10n.eInkCornerButtonsTitle,
                        subtitle: l10n.eInkCornerButtonsSubtitle,
                        value: settings.eInkCornerButtons,
                        onChanged: eInkMode
                            ? (enabled) => commitAppearance(
                                () => ref
                                    .read(
                                      appAppearanceControllerProvider.notifier,
                                    )
                                    .setEInkCornerButtons(enabled),
                              )
                            : null,
                      ),
                      AppSwitchRow(
                        key: const Key('appearance-eink-edge-tap-switch'),
                        title: l10n.appearanceEInkEdgeTapTitle,
                        subtitle: l10n.appearanceEInkEdgeTapSubtitle,
                        value: settings.eInkEdgeTapPaging,
                        onChanged: eInkMode
                            ? (enabled) => commitAppearance(
                                () => ref
                                    .read(
                                      appAppearanceControllerProvider.notifier,
                                    )
                                    .setEInkEdgeTapPaging(enabled),
                              )
                            : null,
                      ),
                      AppSwitchRow(
                        key: const Key('eink-vertical-swipe-switch'),
                        title: l10n.eInkVerticalSwipeTitle,
                        subtitle: l10n.eInkVerticalSwipeSubtitle,
                        value: settings.eInkVerticalSwipePaging,
                        onChanged: eInkMode
                            ? (enabled) => commitAppearance(
                                () => ref
                                    .read(
                                      appAppearanceControllerProvider.notifier,
                                    )
                                    .setEInkVerticalSwipePaging(enabled),
                              )
                            : null,
                      ),
                      AppSwitchRow(
                        key: const Key('eink-hardware-page-keys-switch'),
                        title: l10n.readerHardwarePageKeys,
                        subtitle: l10n.readerHardwarePageKeysSubtitle,
                        value: hardwareKeysAsync.value ?? false,
                        disabled: !hardwareKeysAsync.hasValue,
                        onChanged: commitHardwareKeys,
                      ),
                      _EInkDirectionSelectRow(
                        rowKey: const Key(
                          'eink-hardware-page-key-direction-select',
                        ),
                        title: l10n.readerHardwarePageKeyDirection,
                        subtitle:
                            keyDirectionMode ==
                                HardwarePageKeyDirectionMode.followReadingMode
                            ? l10n.readerHardwarePageKeyDirectionFollowModeSubtitle
                            : l10n.readerHardwarePageKeyDirectionFixedSubtitle,
                        value: keyDirectionMode,
                        enabled:
                            (hardwareKeysAsync.value ?? false) &&
                            keyDirectionAsync.hasValue,
                        options: [
                          AppSelectOption(
                            value: HardwarePageKeyDirectionMode.fixed,
                            label: l10n.readerHardwarePageKeyDirectionFixed,
                          ),
                          AppSelectOption(
                            value:
                                HardwarePageKeyDirectionMode.followReadingMode,
                            label:
                                l10n.readerHardwarePageKeyDirectionFollowMode,
                          ),
                        ],
                        onSelected: (mode) =>
                            unawaited(commitHardwareKeyDirection(mode)),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      l10n.appearanceEInkModeCaption,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EInkDirectionSelectRow extends StatefulWidget {
  const _EInkDirectionSelectRow({
    required this.rowKey,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.options,
    required this.onSelected,
    required this.enabled,
  });

  final Key rowKey;
  final String title;
  final String subtitle;
  final HardwarePageKeyDirectionMode value;
  final List<AppSelectOption<HardwarePageKeyDirectionMode>> options;
  final ValueChanged<HardwarePageKeyDirectionMode> onSelected;
  final bool enabled;

  @override
  State<_EInkDirectionSelectRow> createState() =>
      _EInkDirectionSelectRowState();
}

class _EInkDirectionSelectRowState extends State<_EInkDirectionSelectRow> {
  VoidCallback? _openMenu;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconColor = widget.enabled
        ? scheme.onSurfaceVariant
        : scheme.onSurface.withValues(alpha: 0.38);
    return AppGroupedRow(
      key: widget.rowKey,
      title: widget.title,
      subtitle: widget.subtitle,
      enabled: widget.enabled,
      onTap: widget.enabled ? () => _openMenu?.call() : null,
      trailing: AppPopupMenuButton<HardwarePageKeyDirectionMode>(
        enabled: widget.enabled,
        onSelected: widget.onSelected,
        itemBuilder: (context) => [
          for (final option in widget.options)
            AppPopupMenuItem<HardwarePageKeyDirectionMode>(
              key: AppSelectMenu.itemKeyOf(option.value),
              value: option.value,
              label: option.label,
              checked: option.value == widget.value,
              enabled: option.enabled,
            ),
        ],
        targetBuilder: (context, open) {
          _openMenu = open;
          return AppPrismTheme(
            child: prism_press.PressRegion(
              onTap: widget.enabled ? open : null,
              overlay: prism_press.PressRegion.pressOverlay,
              shape: const CircleBorder(),
              canRequestFocus: false,
              excludeFromSemantics: true,
              child: SizedBox.square(
                dimension: 36,
                child: Icon(Icons.arrow_drop_down, size: 20, color: iconColor),
              ),
            ),
          );
        },
      ),
    );
  }
}
