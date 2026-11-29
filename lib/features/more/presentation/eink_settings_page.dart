import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/app/settings/app_appearance_controller.dart';
import 'package:y300/app/settings/app_appearance_settings.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/hardware_page_keys_provider.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_grouped_list.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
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
