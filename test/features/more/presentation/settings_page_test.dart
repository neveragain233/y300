import 'package:y300/features/messages/application/message_channel_access_controller.dart';
import 'package:y300/core/network/forum_availability.dart';
import 'package:y300/core/preferences/preference_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:y300/features/auth/application/verified_session_owner.dart';
import 'package:y300/features/blacklist/data/providers/blacklist_providers.dart';
import 'package:y300/features/forum/domain/models/forum_webview_launch_models.dart';
import 'package:y300/features/forum/presentation/webview/forum_webview_route_factory.dart';
import 'package:y300/app/settings/app_appearance_controller.dart';
import 'package:y300/app/settings/app_appearance_settings.dart';
import 'package:y300/features/more/presentation/about_page.dart';
import 'package:y300/features/more/presentation/appearance_page.dart';
import 'package:y300/features/more/presentation/eink_settings_page.dart';
import 'package:y300/features/more/presentation/more_debug_tools.dart';
import 'package:y300/features/more/presentation/navigation_management_page.dart';
import 'package:y300/features/more/presentation/settings_page.dart';
import 'package:y300/features/thread/presentation/thread_controls_preferences_controller.dart';
import 'package:y300/features/thread/presentation/thread_controls_settings_page.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_grouped_list.dart';
import 'package:y300/shared/widgets/app_select_menu.dart';
import 'package:y300/shared/widgets/app_switch_row.dart';

import '../../../test_support/localized_test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('settings page groups the migrated entries once', (tester) async {
    await _pumpSettings(tester);
    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const Key('settings-page'))),
    );

    final searchEntry = find.byKey(const Key('settings-search-entry'));
    expect(searchEntry, findsOneWidget);
    expect(tester.getSize(searchEntry).height, greaterThanOrEqualTo(48));
    expect(
      tester.widget<IconButton>(searchEntry).tooltip,
      l10n.settingsSearchTooltip,
    );

    for (final title in [
      l10n.settingsSectionDisplayInterface,
      l10n.settingsSectionReadingPosts,
      l10n.settingsSectionGeneral,
      l10n.settingsSectionNetworkStorage,
      l10n.settingsSectionDebug,
    ]) {
      await _scrollTo(tester, find.text(title));
      expect(find.text(title), findsOneWidget);
    }

    for (final key in [
      'more-appearance-entry',
      'more-eink-entry',
      'more-navigation-management-entry',
      'more-thread-controls-entry',
      'settings-expand-ratings-by-default',
      'more-content-filter-entry',
      'settings-restore-active-reader',
      'settings-language-entry',
      'settings-external-browser',
      'settings-message-channel-disabled',
      'settings-cache-only',
      'more-data-storage-entry',
      'more-about-entry',
      'more-composer-quill-prototype-entry',
      'more-html-renderer-prototype-entry',
    ]) {
      final entry = find.byKey(Key(key));
      await _scrollTo(tester, entry);
      expect(entry, findsOneWidget, reason: key);
    }
  });

  testWidgets('only pushed rows show a chevron', (tester) async {
    await _pumpSettings(tester);

    for (final key in [
      'more-appearance-entry',
      'more-eink-entry',
      'more-navigation-management-entry',
      'more-content-filter-entry',
      'more-thread-controls-entry',
      'more-data-storage-entry',
      'more-about-entry',
    ]) {
      final row = find.byKey(Key(key));
      await _scrollTo(tester, row);
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.chevron_right)),
        findsOneWidget,
        reason: key,
      );
    }
  });

  testWidgets('settings rows open the original pages', (tester) async {
    await _pumpSettings(tester);

    Future<void> openAndReturn(Finder row, Finder page) async {
      await _scrollTo(tester, row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(page, findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings-page')), findsOneWidget);
    }

    await openAndReturn(
      find.byKey(const Key('more-appearance-entry')),
      find.byType(AppearancePage),
    );
    await openAndReturn(
      find.byKey(const Key('more-eink-entry')),
      find.byType(EInkSettingsPage),
    );
    await openAndReturn(
      find.byKey(const Key('more-navigation-management-entry')),
      find.byType(NavigationManagementPage),
    );
    await openAndReturn(
      find.byKey(const Key('more-thread-controls-entry')),
      find.byType(ThreadControlsSettingsPage),
    );

    // 内容过滤与关于沿用原页面；数据与存储仍是弹层入口。
    for (final key in [
      'more-content-filter-entry',
      'more-about-entry',
      'more-data-storage-entry',
    ]) {
      final row = find.byKey(Key(key));
      await _scrollTo(tester, row);
      expect(tester.widget<AppGroupedRow>(row).onTap, isNotNull, reason: key);
    }
    expect(find.byType(AboutPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expand ratings switch toggles and persists preference', (
    tester,
  ) async {
    await _pumpSettings(tester);
    final switchRow = find.byKey(
      const Key('settings-expand-ratings-by-default'),
    );
    await _scrollTo(tester, switchRow);
    expect(tester.widget<AppSwitchRow>(switchRow).value, isTrue);

    await tester.tap(switchRow);
    await tester.pumpAndSettle();

    expect(tester.widget<AppSwitchRow>(switchRow).value, isFalse);
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const Key('settings-page'))),
    );
    expect(
      container
          .read(threadControlsPreferencesControllerProvider)
          .requireValue
          .expandRatingsByDefault,
      isFalse,
    );
  });

  testWidgets('message channel setting persists across provider containers', (
    tester,
  ) async {
    await _pumpSettings(tester);
    final page = find.byKey(const Key('settings-page'));
    final toggle = find.descendant(
      of: page,
      matching: find.byKey(const Key('settings-message-channel-disabled')),
    );
    await _scrollTo(tester, toggle);
    expect(tester.widget<AppSwitchRow>(toggle).value, isFalse);
    await tester.tap(toggle);
    await tester.pump();
    expect(tester.widget<AppSwitchRow>(toggle).value, isTrue);
    final next = ProviderContainer.test();
    expect(await next.read(messageChannelAccessProvider.future), isTrue);
  });

  testWidgets(
    'reader restore and external browser choices are persisted from settings',
    (tester) async {
      await _pumpSettings(tester);
      final page = find.byKey(const Key('settings-page'));
      final l10n = AppLocalizations.of(tester.element(page));
      Finder row(String key) =>
          find.descendant(of: page, matching: find.byKey(Key(key)));
      final restore = row('settings-restore-active-reader');
      await _scrollTo(tester, restore);
      expect(tester.widget<AppSwitchRow>(restore).value, isFalse);
      await tester.tap(restore);
      await tester.pump();
      final browser = row('settings-external-browser');
      await _scrollTo(tester, browser);
      await tester.tap(browser);
      await tester.pumpAndSettle();

      menuItemSemantics(Object value) => tester.getSemantics(
        find
            .descendant(
              of: find.byKey(AppSelectMenu.itemKeyOf(value)),
              matching: find.byType(Semantics),
            )
            .first,
      );

      expect(
        menuItemSemantics(false),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      expect(
        menuItemSemantics(true),
        isSemantics(hasCheckedState: true, isChecked: false),
      );

      await tester.tap(find.byKey(AppSelectMenu.itemKeyOf(true)));
      await tester.pumpAndSettle();

      expect(find.byKey(AppSelectMenu.itemKeyOf(true)), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(PreferenceKeys.restoreReader.name), isTrue);
      expect(prefs.getBool(PreferenceKeys.externalBrowser.name), isTrue);
      expect(
        tester.widget<AppGroupedRow>(browser).subtitle,
        l10n.externalBrowserStandalone,
      );

      await tester.tap(browser);
      await tester.pumpAndSettle();
      expect(
        menuItemSemantics(true),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      expect(
        menuItemSemantics(false),
        isSemantics(hasCheckedState: true, isChecked: false),
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    },
  );

  testWidgets('language row updates and persists app language from settings', (
    tester,
  ) async {
    await _pumpSettings(tester);
    final page = find.byKey(const Key('settings-page'));
    final l10n = AppLocalizations.of(tester.element(page));
    final languageRow = find.byKey(const Key('settings-language-entry'));
    await _scrollTo(tester, languageRow);
    expect(
      tester.widget<AppGroupedRow>(languageRow).subtitle,
      l10n.appLanguageSystem,
    );

    await tester.tap(languageRow);
    await tester.pumpAndSettle();

    menuItemSemantics(AppLanguage value) => tester.getSemantics(
      find
          .descendant(
            of: find.byKey(AppSelectMenu.itemKeyOf(value)),
            matching: find.byType(Semantics),
          )
          .first,
    );

    expect(
      find.byKey(AppSelectMenu.itemKeyOf(AppLanguage.system)),
      findsOneWidget,
    );
    expect(
      find.byKey(AppSelectMenu.itemKeyOf(AppLanguage.simplifiedChinese)),
      findsOneWidget,
    );
    expect(
      find.byKey(AppSelectMenu.itemKeyOf(AppLanguage.traditionalChinese)),
      findsOneWidget,
    );
    expect(
      menuItemSemantics(AppLanguage.system),
      isSemantics(hasCheckedState: true, isChecked: true),
    );
    expect(
      menuItemSemantics(AppLanguage.simplifiedChinese),
      isSemantics(hasCheckedState: true, isChecked: false),
    );
    expect(
      menuItemSemantics(AppLanguage.traditionalChinese),
      isSemantics(hasCheckedState: true, isChecked: false),
    );

    await tester.tap(
      find.byKey(AppSelectMenu.itemKeyOf(AppLanguage.traditionalChinese)),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(AppSelectMenu.itemKeyOf(AppLanguage.traditionalChinese)),
      findsNothing,
    );
    final container = ProviderScope.containerOf(tester.element(page));
    expect(
      container.read(appAppearanceControllerProvider).value?.languagePreference,
      AppLanguage.traditionalChinese,
    );
    expect(
      tester.widget<AppGroupedRow>(languageRow).subtitle,
      l10n.appLanguageTraditionalChinese,
    );

    await tester.tap(languageRow);
    await tester.pumpAndSettle();
    expect(
      menuItemSemantics(AppLanguage.traditionalChinese),
      isSemantics(hasCheckedState: true, isChecked: true),
    );
    expect(
      menuItemSemantics(AppLanguage.system),
      isSemantics(hasCheckedState: true, isChecked: false),
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  });

  testWidgets('debug group disappears when debug tools provide no rows', (
    tester,
  ) async {
    await _pumpSettings(tester, debugTools: const _NoDebugTools());
    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const Key('settings-page'))),
    );

    expect(find.text(l10n.settingsSectionDebug), findsNothing);
    expect(
      find.byKey(const Key('more-composer-quill-prototype-entry')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('more-html-renderer-prototype-entry')),
      findsNothing,
    );
  });

  testWidgets('managed blacklist web route pops on root back', (tester) async {
    final launched = <ForumWebViewLaunchConfig>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          forumAvailabilityProvider.overrideWith((_) => ForumAvailability()),
          blacklistAutoSyncProvider.overrideWithValue(false),
          verifiedSessionOwnerProvider.overrideWithValue((
            uid: '11',
            revision: 1,
          )),
          forumWebViewRouteFactoryProvider.overrideWithValue((config) {
            launched.add(config);
            return MaterialPageRoute<void>(
              builder: (_) => const Scaffold(
                key: Key('fake-blacklist-webview'),
                body: SizedBox.shrink(),
              ),
            );
          }),
        ],
        child: const LocalizedTestApp(
          home: SettingsPage(debugTools: _NoDebugTools()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final contentFilter = find.byKey(const Key('more-content-filter-entry'));
    await _scrollTo(tester, contentFilter);
    await tester.tap(contentFilter);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('content-filter-web-blacklist-entry')),
    );
    await tester.pumpAndSettle();

    final openWeb = find.byKey(const Key('content-filter-open-blacklist-web'));
    expect(openWeb, findsOneWidget);
    await tester.tap(openWeb);
    await tester.pumpAndSettle();
    expect(launched, hasLength(1));
    expect(launched.single.popOnRootBack, isTrue);
    expect(launched.single.purpose, ForumWebViewHostPurpose.form);
    expect(
      launched.single.navigationPolicy,
      ForumWebViewNavigationPolicy.keepWebView,
    );
  });
}

Future<void> _pumpSettings(
  WidgetTester tester, {
  MoreDebugTools debugTools = const MoreDebugTools(),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        forumAvailabilityProvider.overrideWith((_) => ForumAvailability()),
      ],
      child: LocalizedTestApp(home: SettingsPage(debugTools: debugTools)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('settings-page-list')),
        matching: find.byType(Scrollable),
      ),
    );
  } else {
    await Scrollable.ensureVisible(tester.element(finder));
  }
  await tester.pumpAndSettle();
}

class _NoDebugTools extends MoreDebugTools {
  const _NoDebugTools();

  @override
  List<Widget> buildTiles(BuildContext context, AppLocalizations l10n) =>
      const <Widget>[];
}
