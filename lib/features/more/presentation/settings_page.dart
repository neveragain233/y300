import 'dart:async';

import 'package:y300/features/messages/application/message_channel_access_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/press_region.dart' as prism_press;
import 'package:y300/core/links/external_link_opener.dart';
import 'package:y300/core/network/forum_availability.dart';
import 'package:y300/features/reader_shared/application/active_reader_session.dart';
import 'package:y300/app/navigation/main_navigation_settings_controller.dart';
import 'package:y300/app/settings/app_appearance_controller.dart';
import 'package:y300/app/settings/app_appearance_settings.dart';
import 'package:y300/core/config/app_config.dart';
import 'package:y300/features/auth/application/verified_session_owner.dart';
import 'package:y300/features/content_filter/presentation/content_filter_page.dart';
import 'package:y300/features/forum/presentation/webview/forum_webview_driver.dart';
import 'package:y300/features/forum/presentation/webview/forum_webview_route_factory.dart';
import 'package:y300/features/more/presentation/about_page.dart';
import 'package:y300/features/more/presentation/appearance_page.dart';
import 'package:y300/features/more/presentation/data_storage_page.dart';
import 'package:y300/features/more/presentation/eink_settings_page.dart';
import 'package:y300/features/more/presentation/more_debug_tools.dart';
import 'package:y300/features/more/presentation/navigation_management_page.dart';
import 'package:y300/features/more/presentation/settings_search/settings_search_anchor.dart';
import 'package:y300/features/more/presentation/settings_search/settings_search_index.dart';
import 'package:y300/features/more/presentation/settings_search/settings_search_page.dart';
import 'package:y300/features/thread/domain/models/thread_controls_preferences.dart';
import 'package:y300/features/thread/presentation/thread_controls_preferences_controller.dart';
import 'package:y300/features/thread/presentation/thread_controls_settings_page.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_grouped_list.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
import 'package:y300/shared/widgets/app_popup_menu.dart';
import 'package:y300/shared/widgets/app_prism_theme.dart';
import 'package:y300/shared/widgets/app_select_menu.dart';
import 'package:y300/shared/widgets/app_switch_row.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/shared/widgets/transient_feedback.dart';

/// 全屏设置主页：把原先散在“我的”里的应用偏好收敛为四个分组。
///
/// 进入下级页的行显示箭头；数据与存储进入独立全屏页；调试分组只
/// 在 Debug 构建出现。外观、导航管理等沿用原页面和原保存路径，这里只负责
/// 入口和路由。
///
/// 顶栏搜索入口打开本地索引搜索页；选中结果后由本页统一转场：设置内分组
/// 就地滚动并短暂高亮，外观分组压入带锚点的外观页，下级页直接打开。
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key, this.debugTools = const MoreDebugTools()});

  static const String routeName = '/more/settings';

  /// 可注入的调试工具入口，便于验证分组门控；生产默认取 Debug 构建的行。
  final MoreDebugTools debugTools;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final SettingsSearchRevealController _revealController =
      SettingsSearchRevealController();

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final navigationReady =
        ref.watch(mainNavigationSettingsControllerProvider).value != null;
    final controlsPreferences = ref
        .watch(threadControlsPreferencesControllerProvider)
        .value;
    final access = ref.watch(messageChannelAccessProvider);
    final externalBrowser = ref.watch(externalBrowserPreferenceProvider).value;
    final appearance =
        ref.watch(appAppearanceControllerProvider).asData?.value ??
        AppAppearanceSettings.defaults();
    final debugTiles = widget.debugTools.buildTiles(context, l10n);
    return Scaffold(
      key: const Key('settings-page'),
      appBar: AppPageAppBar(
        title: l10n.moreSectionSettings,
        actions: [
          IconButton(
            key: const Key('settings-search-entry'),
            tooltip: l10n.settingsSearchTooltip,
            style: IconButton.styleFrom(minimumSize: const Size.square(48)),
            onPressed: () => _openSearch(includeDebug: debugTiles.isNotEmpty),
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: EInkScrollPager(
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SingleChildScrollView(
                key: const Key('settings-page-list'),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _anchor(
                      SettingsSearchTarget.settingsDisplayInterface,
                      AppGroupedSection(
                        title: l10n.settingsSectionDisplayInterface,
                        margin: EdgeInsets.zero,
                        children: [
                          AppGroupedRow(
                            key: const Key('more-appearance-entry'),
                            leading: const Icon(Icons.palette_outlined),
                            title: l10n.appearanceTitle,
                            showChevron: true,
                            onTap: () => _pushPage(const AppearancePage()),
                          ),
                          AppGroupedRow(
                            key: const Key('more-eink-entry'),
                            leading: const Icon(
                              Icons.chrome_reader_mode_outlined,
                            ),
                            title: l10n.appearanceEInkSectionTitle,
                            subtitle: appearance.eInkMode
                                ? l10n.eInkStatusEnabled
                                : l10n.eInkStatusDisabled,
                            showChevron: true,
                            onTap: () => _pushPage(const EInkSettingsPage()),
                          ),
                          AppGroupedRow(
                            key: const Key('more-navigation-management-entry'),
                            leading: const Icon(Icons.view_week_outlined),
                            title: l10n.moreNavigationManagement,
                            enabled: navigationReady,
                            showChevron: true,
                            onTap: navigationReady
                                ? () => _pushPage(
                                    const NavigationManagementPage(),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                    _anchor(
                      SettingsSearchTarget.settingsReadingPosts,
                      AppGroupedSection(
                        title: l10n.settingsSectionReadingPosts,
                        margin: EdgeInsets.zero,
                        children: [
                          AppGroupedRow(
                            key: const Key('more-thread-controls-entry'),
                            leading: const Icon(Icons.touch_app_outlined),
                            title: l10n.threadControlsTitle,
                            showChevron: true,
                            onTap: () =>
                                _pushPage(const ThreadControlsSettingsPage()),
                          ),
                          AppSwitchRow(
                            key: const Key(
                              'settings-expand-ratings-by-default',
                            ),
                            leading: const Icon(Icons.favorite_outline),
                            title: l10n.threadExpandRatingsByDefault,
                            subtitle: l10n.threadExpandRatingsByDefaultHint,
                            disabled: controlsPreferences == null,
                            value:
                                controlsPreferences?.expandRatingsByDefault ??
                                true,
                            onChanged: controlsPreferences == null
                                ? null
                                : (value) => unawaited(
                                    _saveThreadPreferences(
                                      context,
                                      l10n,
                                      controlsPreferences.copyWith(
                                        expandRatingsByDefault: value,
                                      ),
                                    ),
                                  ),
                          ),
                          AppSwitchRow(
                            key: const Key('settings-restore-active-reader'),
                            title: l10n.restoreActiveReader,
                            leading: const Icon(Icons.auto_stories_outlined),
                            value:
                                ref
                                    .watch(restoreReaderPreferenceProvider)
                                    .value ??
                                false,
                            disabled: !ref
                                .watch(restoreReaderPreferenceProvider)
                                .hasValue,
                            onChanged: (enabled) async {
                              try {
                                await ref
                                    .read(
                                      restoreReaderPreferenceProvider.notifier,
                                    )
                                    .set(enabled);
                              } catch (_) {
                                if (context.mounted) {
                                  showTransientSnackBar(
                                    context,
                                    l10n.threadControlsSaveFailed,
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: AppGroupedSection(
                        margin: EdgeInsets.zero,
                        children: [
                          AppGroupedRow(
                            key: const Key('more-content-filter-entry'),
                            leading: const Icon(Icons.visibility_off_outlined),
                            title: l10n.contentFilterEntry,
                            showChevron: true,
                            onTap: _pushContentFilter,
                          ),
                        ],
                      ),
                    ),
                    _anchor(
                      SettingsSearchTarget.settingsGeneral,
                      AppGroupedSection(
                        title: l10n.settingsSectionGeneral,
                        margin: EdgeInsets.zero,
                        children: [
                          _SettingsSelectRow<AppLanguage>(
                            rowKey: const Key('settings-language-entry'),
                            leading: const Icon(Icons.translate_outlined),
                            title: l10n.appLanguageSectionTitle,
                            subtitle: _languageLabel(
                              l10n,
                              appearance.languagePreference,
                            ),
                            value: appearance.languagePreference,
                            options: [
                              for (final language in AppLanguage.values)
                                AppSelectOption<AppLanguage>(
                                  value: language,
                                  label: _languageLabel(l10n, language),
                                ),
                            ],
                            onSelected: (next) => unawaited(
                              _saveLanguage(
                                next,
                                appearance.languagePreference,
                              ),
                            ),
                          ),
                          _SettingsSelectRow<bool>(
                            rowKey: const Key('settings-external-browser'),
                            leading: const Icon(Icons.open_in_browser),
                            title: l10n.externalBrowserPreference,
                            subtitle: externalBrowser == true
                                ? l10n.externalBrowserStandalone
                                : l10n.externalBrowserInApp,
                            value: externalBrowser,
                            enabled: externalBrowser != null,
                            options: [
                              AppSelectOption<bool>(
                                value: false,
                                label: l10n.externalBrowserInApp,
                              ),
                              AppSelectOption<bool>(
                                value: true,
                                label: l10n.externalBrowserStandalone,
                              ),
                            ],
                            onSelected: (next) => unawaited(
                              _saveExternalBrowser(next, externalBrowser),
                            ),
                          ),
                          AppSwitchRow(
                            key: const Key('settings-message-channel-disabled'),
                            leading: const Icon(
                              Icons.notifications_off_outlined,
                            ),
                            title: l10n.messageChannelDisable,
                            subtitle: l10n.messageChannelDisableHint,
                            value: access.value ?? false,
                            disabled: !access.hasValue,
                            onChanged: (value) async {
                              try {
                                await ref
                                    .read(messageChannelAccessProvider.notifier)
                                    .setDisabled(value);
                              } catch (_) {
                                if (context.mounted) {
                                  showTransientSnackBar(
                                    context,
                                    l10n.threadControlsSaveFailed,
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    _anchor(
                      SettingsSearchTarget.settingsNetworkStorage,
                      AppGroupedSection(
                        title: l10n.settingsSectionNetworkStorage,
                        margin: EdgeInsets.zero,
                        children: [
                          AppSwitchRow(
                            key: const Key('settings-cache-only'),
                            title: l10n.networkForceCache,
                            leading: const Icon(Icons.offline_bolt_outlined),
                            value: ref.watch(forumAvailabilityProvider).forced,
                            onChanged: ref
                                .read(forumAvailabilityProvider)
                                .setManual,
                          ),
                          AppGroupedRow(
                            key: const Key('more-data-storage-entry'),
                            leading: const Icon(Icons.storage_outlined),
                            title: l10n.moreDataAndStorage,
                            showChevron: true,
                            onTap: () => _pushPage(const DataStoragePage()),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: AppGroupedSection(
                        margin: EdgeInsets.zero,
                        children: [
                          AppGroupedRow(
                            key: const Key('more-about-entry'),
                            leading: const Icon(Icons.info_outline),
                            title: l10n.moreAbout,
                            showChevron: true,
                            onTap: () => _pushPage(const AboutPage()),
                          ),
                        ],
                      ),
                    ),
                    if (debugTiles.isNotEmpty)
                      _anchor(
                        SettingsSearchTarget.settingsDebug,
                        AppGroupedSection(
                          title: l10n.settingsSectionDebug,
                          margin: EdgeInsets.zero,
                          children: debugTiles,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 分组间距放在锚点外，高亮描边只围住标题与分组表面。
  Widget _anchor(SettingsSearchTarget target, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SettingsSearchSectionAnchor(
        key: Key('settings-search-anchor-${target.name}'),
        revealController: _revealController,
        target: target,
        child: child,
      ),
    );
  }

  Future<void> _openSearch({required bool includeDebug}) async {
    final target = await Navigator.of(context).push<SettingsSearchTarget>(
      MaterialPageRoute<SettingsSearchTarget>(
        settings: const RouteSettings(name: SettingsSearchPage.routeName),
        builder: (_) => SettingsSearchPage(includeDebug: includeDebug),
      ),
    );
    if (!mounted || target == null) {
      return;
    }
    await _openSearchTarget(target);
  }

  /// 搜索结果只有一条统一转场：设置内分组就地定位，其余页面压入或弹层。
  Future<void> _openSearchTarget(SettingsSearchTarget target) async {
    if (target.page == SettingsSearchPageKind.appearance) {
      await _pushPage(AppearancePage(initialSection: target));
      return;
    }
    if (target.isSectionAnchor) {
      _revealController.reveal(target);
      return;
    }
    switch (target) {
      case SettingsSearchTarget.eInkSettings:
        await _pushPage(const EInkSettingsPage());
      case SettingsSearchTarget.navigationManagement:
        await _pushPage(const NavigationManagementPage());
      case SettingsSearchTarget.contentFilter:
        await _pushContentFilter();
      case SettingsSearchTarget.threadControls:
        await _pushPage(const ThreadControlsSettingsPage());
      case SettingsSearchTarget.dataStorage:
        await _pushPage(const DataStoragePage());
      case SettingsSearchTarget.about:
        await _pushPage(const AboutPage());
      default:
        break;
    }
  }

  Future<void> _saveLanguage(AppLanguage next, AppLanguage current) async {
    if (next == current) return;
    try {
      await ref
          .read(appAppearanceControllerProvider.notifier)
          .setLanguagePreference(next);
    } catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        showTransientSnackBar(context, l10n.appLanguageSaveFailed('$error'));
      }
    }
  }

  Future<void> _saveExternalBrowser(bool next, bool? current) async {
    if (next == current) return;
    try {
      await ref.read(externalBrowserPreferenceProvider.notifier).set(next);
    } catch (_) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        showTransientSnackBar(context, l10n.threadControlsSaveFailed);
      }
    }
  }

  Future<void> _pushPage(Widget page) {
    return Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _saveThreadPreferences(
    BuildContext context,
    AppLocalizations l10n,
    ThreadControlsPreferences next,
  ) async {
    final saved = await ref
        .read(threadControlsPreferencesControllerProvider.notifier)
        .savePreferences(next);
    if (!saved && context.mounted) {
      showTransientSnackBar(context, l10n.threadControlsSaveFailed);
    }
  }

  Future<void> _pushContentFilter() {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ContentFilterPage(
          managedBlacklistRouteBuilder: _managedBlacklistRoute(ref),
        ),
      ),
    );
  }

  Route<void> Function() _managedBlacklistRoute(WidgetRef ref) {
    return () {
      final owner = ref.read(verifiedSessionOwnerProvider);
      return ref.read(forumWebViewRouteFactoryProvider)(
        ForumWebViewLaunchConfig(
          initialUri: Uri.parse(AppConfig.siteBaseUrl).replace(
            path: '/home.php',
            queryParameters: <String, String>{
              'mod': 'space',
              'do': 'friend',
              'view': 'blacklist',
            },
          ),
          popOnRootBack: true,
          purpose: ForumWebViewHostPurpose.form,
          navigationPolicy: ForumWebViewNavigationPolicy.keepWebView,
          expectedAccountId: owner?.uid,
        ),
      );
    };
  }
}

String _languageLabel(AppLocalizations l10n, AppLanguage language) {
  return switch (language) {
    AppLanguage.system => l10n.appLanguageSystem,
    AppLanguage.simplifiedChinese => l10n.appLanguageSimplifiedChinese,
    AppLanguage.traditionalChinese => l10n.appLanguageTraditionalChinese,
  };
}

class _SettingsSelectRow<T> extends StatefulWidget {
  const _SettingsSelectRow({
    this.rowKey,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.options,
    required this.onSelected,
    this.enabled = true,
  });

  final Key? rowKey;
  final Widget leading;
  final String title;
  final String subtitle;
  final T? value;
  final List<AppSelectOption<T>> options;
  final ValueChanged<T> onSelected;
  final bool enabled;

  @override
  State<_SettingsSelectRow<T>> createState() => _SettingsSelectRowState<T>();
}

class _SettingsSelectRowState<T> extends State<_SettingsSelectRow<T>> {
  VoidCallback? _openMenu;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconColor = widget.enabled
        ? scheme.onSurfaceVariant
        : scheme.onSurface.withValues(alpha: 0.38);
    return AppGroupedRow(
      key: widget.rowKey,
      leading: widget.leading,
      title: widget.title,
      subtitle: widget.subtitle,
      enabled: widget.enabled,
      onTap: widget.enabled ? () => _openMenu?.call() : null,
      trailing: AppPopupMenuButton<T>(
        enabled: widget.enabled,
        onSelected: widget.onSelected,
        itemBuilder: (context) => [
          for (final option in widget.options)
            AppPopupMenuItem<T>(
              key: AppSelectMenu.itemKeyOf(option.value),
              value: option.value,
              label: option.label,
              checked: widget.value != null && option.value == widget.value,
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
