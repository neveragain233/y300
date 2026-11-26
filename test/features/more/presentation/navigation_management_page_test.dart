import 'dart:async';

import 'package:y300/core/preferences/preference_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

import '../../../test_support/localized_test_app.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y300/app/navigation/main_destination_page.dart';
import 'package:y300/app/navigation/main_navigation_settings.dart';
import 'package:y300/app/navigation/main_navigation_grouping.dart';
import 'package:y300/app/navigation/main_navigation_group_presentation.dart';
import 'package:y300/app/navigation/main_navigation_settings_controller.dart';
import 'package:y300/app/navigation/main_navigation_settings_repository.dart';
import 'package:y300/features/messages/presentation/message_center_page.dart';
import 'package:y300/features/messages/presentation/message_feed_providers.dart';
import 'package:y300/features/more/presentation/navigation_management_page.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_select_menu.dart';
import 'package:y300/shared/widgets/app_switch_row.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'closed message navigation row cannot open or change visibility',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        PreferenceKeys.messageChannelDisabled.name: true,
      });
      final repository = _FakeMainNavigationSettingsRepository(
        settings: MainNavigationSettings.defaults(),
      );
      final opened = <MainShellDestination>[];
      await _pumpPage(tester, repository, opened: opened);
      final root = find.byKey(const Key('navigation-management-page'));
      final entry = find.descendant(
        of: root,
        matching: find.byKey(const Key('navigation-management-open-messages')),
      );
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      final toggle = find.descendant(
        of: root,
        matching: find.byKey(
          const Key('navigation-management-visible-messages'),
        ),
      );
      expect(tester.widget<AppSwitch>(toggle).onChanged, isNull);
      expect(opened, isEmpty);
    },
  );

  testWidgets('opens visible and hidden destinations without changing settings', (
    tester,
  ) async {
    final initialSettings = MainNavigationSettings(
      managedOrder: MainShellDestination.defaultManagedOrder.reversed.toList(),
      hiddenDestinations: MainShellDestination.defaultManagedOrder
          .where((destination) => destination != MainShellDestination.comic)
          .toSet(),
    );
    final repository = _FakeMainNavigationSettingsRepository(
      settings: initialSettings,
    );
    final opened = <MainShellDestination>[];
    await _pumpPage(tester, repository, opened: opened);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(NavigationManagementPage)),
    );

    for (final destination in MainNavigationGrouping.configurableGroups(
      initialSettings,
    )) {
      final entry = find.byKey(
        ValueKey('navigation-management-open-${destination.name}'),
      );
      // Icon, title and the remaining middle area all open the same route.
      for (final hit in ['icon', 'title', 'space']) {
        if (hit == 'space') {
          final rect = tester.getRect(entry);
          await tester.tapAt(Offset(rect.right - 8, rect.center.dy));
        } else {
          await tester.tap(
            find.descendant(
              of: entry,
              matching: hit == 'icon'
                  ? find.byIcon(destination.icon)
                  : find.text(destination.localizedLabel(l10n)),
            ),
          );
        }
        await tester.pumpAndSettle();
        expect(opened.last, MainNavigationGrouping.members(destination).first);
        expect(
          find.byKey(
            ValueKey(
              'opened-${MainNavigationGrouping.members(destination).first.name}',
            ),
          ),
          findsOneWidget,
        );
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(NavigationManagementPage), findsOneWidget);
      }
    }
    expect(opened, hasLength(12));
    expect(repository.savedSettings, isEmpty);
    expect(await repository.load(), initialSettings);
  });

  testWidgets('opens the hidden message center through the shared route', (
    tester,
  ) async {
    final repository = _FakeMainNavigationSettingsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mainNavigationSettingsRepositoryProvider.overrideWithValue(
            repository,
          ),
          messageAccountIdProvider.overrideWithValue(null),
        ],
        child: const LocalizedTestApp(home: NavigationManagementPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('navigation-management-open-messages')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MessageCenterPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationManagementPage), findsOneWidget);
    expect(
      tester
          .widget<AppSwitch>(
            find.byKey(const Key('navigation-management-visible-messages')),
          )
          .value,
      isFalse,
    );
    expect(repository.savedSettings, isEmpty);
  });

  testWidgets('switches and drag handles do not open a destination', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _FakeMainNavigationSettingsRepository();
    final opened = <MainShellDestination>[];
    await _pumpPage(tester, repository, opened: opened);
    await tester.tap(
      find.byKey(const Key('navigation-management-visible-favorites')),
    );
    await tester.pumpAndSettle();
    final handle = find.byKey(const Key('navigation-management-drag-forum'));
    await tester.tap(handle);
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await gesture.moveBy(const Offset(0, 140));
    await tester.pump(const Duration(milliseconds: 500));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(repository.savedSettings.length, greaterThanOrEqualTo(2));
    expect(
      repository.savedSettings.last.managedOrder.first,
      isNot(MainShellDestination.forum),
    );
    expect(find.byType(NavigationManagementPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled controls stay separate from navigation while saving', (
    tester,
  ) async {
    final saveCompleter = Completer<void>();
    final repository = _FakeMainNavigationSettingsRepository(
      saveCompleter: saveCompleter,
    );
    final opened = <MainShellDestination>[];
    await _pumpPage(tester, repository, opened: opened);
    await tester.tap(
      find.byKey(const Key('navigation-management-visible-favorites')),
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const Key('navigation-management-visible-bookshelf')),
    );
    await tester.tap(
      find.byKey(const Key('navigation-management-drag-bookshelf')),
    );
    expect(opened, isEmpty);
    await tester.tap(
      find.byKey(const Key('navigation-management-open-bookshelf')),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(opened, [MainShellDestination.comic]);
    saveCompleter.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(repository.savedSettings, hasLength(1));
    expect(find.byType(NavigationManagementPage), findsOneWidget);
  });

  testWidgets('disables reset until settings finish loading', (tester) async {
    final loadCompleter = Completer<void>();
    final repository = _FakeMainNavigationSettingsRepository(
      loadCompleter: loadCompleter,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mainNavigationSettingsRepositoryProvider.overrideWithValue(
            repository,
          ),
        ],
        child: const LocalizedTestApp(home: NavigationManagementPage()),
      ),
    );
    await tester.pump();

    expect(
      tester
          .widget<IconButton>(
            find.byKey(const Key('navigation-management-reset')),
          )
          .onPressed,
      isNull,
    );

    loadCompleter.complete();
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<IconButton>(
            find.byKey(const Key('navigation-management-reset')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('shows all managed destinations and never lists More', (
    tester,
  ) async {
    final repository = _FakeMainNavigationSettingsRepository();
    await _pumpPage(tester, repository);

    final l10n = AppLocalizations.of(
      tester.element(find.byType(NavigationManagementPage)),
    );
    for (final name in ['forum', 'favorites', 'bookshelf', 'messages']) {
      expect(
        find.byKey(ValueKey('navigation-management-item-$name')),
        findsOneWidget,
      );
    }
    expect(
      find.byKey(const Key('navigation-management-item-history')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('navigation-management-item-blogs')),
      findsNothing,
    );
    expect(find.text(l10n.navigationStartupPage), findsOneWidget);
    expect(find.byType(AppSwitch), findsNWidgets(4));
    final messageToggle = find.byKey(
      const ValueKey<String>('navigation-management-visible-messages'),
    );
    expect(tester.widget<AppSwitch>(messageToggle).value, isFalse);
    await tester.tap(messageToggle);
    await tester.pumpAndSettle();
    expect(
      repository.savedSettings.single.isVisible(MainShellDestination.messages),
      isTrue,
    );
  });

  testWidgets('visibility changes persist immediately', (tester) async {
    final repository = _FakeMainNavigationSettingsRepository();
    await _pumpPage(tester, repository);

    await tester.tap(
      find.byKey(
        const ValueKey<String>('navigation-management-visible-favorites'),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.savedSettings, hasLength(1));
    expect(
      repository.savedSettings.single.hiddenDestinations,
      contains(MainShellDestination.favorites),
    );
  });

  testWidgets('reorder uses the complete managed list including hidden items', (
    tester,
  ) async {
    final repository = _FakeMainNavigationSettingsRepository(
      settings: MainNavigationSettings(
        managedOrder: MainShellDestination.defaultManagedOrder,
        hiddenDestinations: const <MainShellDestination>{
          MainShellDestination.favorites,
        },
      ),
    );
    await _pumpPage(tester, repository);
    final list = tester.widget<ReorderableListView>(
      find.byKey(const Key('navigation-management-list')),
    );

    list.onReorderItem!(0, 2);
    await tester.pumpAndSettle();

    expect(repository.savedSettings.single.managedOrder.take(3), const [
      MainShellDestination.favorites,
      MainShellDestination.comic,
      MainShellDestination.novel,
    ]);
    expect(
      repository.savedSettings.single.hiddenDestinations,
      contains(MainShellDestination.favorites),
    );
  });

  testWidgets('rejects hiding the final visible destination', (tester) async {
    final repository = _FakeMainNavigationSettingsRepository(
      settings: MainNavigationSettings(
        managedOrder: MainShellDestination.defaultManagedOrder,
        hiddenDestinations: const <MainShellDestination>{
          MainShellDestination.favorites,
          MainShellDestination.comic,
          MainShellDestination.novel,
          MainShellDestination.history,
          MainShellDestination.blogs,
          MainShellDestination.messages,
        },
      ),
    );
    await _pumpPage(tester, repository);

    await tester.tap(
      find.byKey(const ValueKey<String>('navigation-management-visible-forum')),
    );
    await tester.pumpAndSettle();

    expect(repository.savedSettings, isEmpty);
    expect(find.text('至少保留一个导航项'), findsOneWidget);
  });

  testWidgets('locks controls while saving and restores them afterward', (
    tester,
  ) async {
    final saveCompleter = Completer<void>();
    final repository = _FakeMainNavigationSettingsRepository(
      saveCompleter: saveCompleter,
    );
    await _pumpPage(tester, repository);

    await tester.tap(
      find.byKey(
        const ValueKey<String>('navigation-management-visible-favorites'),
      ),
    );
    await tester.pump();

    expect(
      find.byKey(const Key('navigation-management-saving')),
      findsOneWidget,
    );
    final novelSwitch = tester.widget<AppSwitch>(
      find.byKey(
        const ValueKey<String>('navigation-management-visible-bookshelf'),
      ),
    );
    expect(novelSwitch.onChanged, isNull);

    saveCompleter.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('navigation-management-saving')), findsNothing);
  });

  testWidgets('save failure rolls back and shows stable feedback', (
    tester,
  ) async {
    final repository = _FakeMainNavigationSettingsRepository(failOnSave: true);
    await _pumpPage(tester, repository);

    await tester.tap(
      find.byKey(
        const ValueKey<String>('navigation-management-visible-favorites'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('导航栏设置保存失败'), findsOneWidget);
    expect(
      tester
          .widget<AppSwitch>(
            find.byKey(
              const ValueKey<String>('navigation-management-visible-favorites'),
            ),
          )
          .value,
      isTrue,
    );
  });

  testWidgets('startup page select commits once and cancels without saving', (
    tester,
  ) async {
    final repository = _FakeMainNavigationSettingsRepository();
    await _pumpPage(tester, repository);
    final select = find.byKey(const Key('navigation-startup-page'));

    // 旧的展开选项已换成同一套锚定菜单。
    expect(find.byType(DropdownButton<MainStartupPage>), findsNothing);
    await tester.tap(select);
    await tester.pumpAndSettle();
    final current = tester.getSemantics(
      find
          .descendant(
            of: find.byKey(AppSelectMenu.itemKeyOf(MainStartupPage.forum)),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(current, isSemantics(hasCheckedState: true, isChecked: true));

    // 点外取消不提交，也不触发保存。
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(repository.savedSettings, isEmpty);

    await tester.tap(select);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(AppSelectMenu.itemKeyOf(MainStartupPage.bookshelf)),
    );
    await tester.pumpAndSettle();
    expect(repository.savedSettings, hasLength(1));
    expect(
      repository.savedSettings.single.startupPage,
      MainStartupPage.bookshelf,
    );
  });

  testWidgets('startup page select stays closed while saving', (tester) async {
    final saveCompleter = Completer<void>();
    final repository = _FakeMainNavigationSettingsRepository(
      saveCompleter: saveCompleter,
    );
    await _pumpPage(tester, repository);

    await tester.tap(
      find.byKey(
        const ValueKey<String>('navigation-management-visible-favorites'),
      ),
    );
    await tester.pump();
    expect(
      find.byKey(const Key('navigation-management-saving')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('navigation-startup-page')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(AppSelectMenu.itemKeyOf(MainStartupPage.bookshelf)),
      findsNothing,
    );

    saveCompleter.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('navigation-management-saving')), findsNothing);
  });

  testWidgets('reset restores visibility and the default order', (
    tester,
  ) async {
    final repository = _FakeMainNavigationSettingsRepository(
      settings: MainNavigationSettings(
        managedOrder: const <MainShellDestination>[
          MainShellDestination.history,
          MainShellDestination.novel,
          MainShellDestination.comic,
          MainShellDestination.favorites,
          MainShellDestination.forum,
        ],
        hiddenDestinations: const <MainShellDestination>{
          MainShellDestination.forum,
        },
      ),
    );
    await _pumpPage(tester, repository);

    await tester.tap(find.byKey(const Key('navigation-management-reset')));
    await tester.pumpAndSettle();

    expect(repository.savedSettings.single, MainNavigationSettings.defaults());
  });
}

Future<void> _pumpPage(
  WidgetTester tester,
  MainNavigationSettingsRepository repository, {
  List<MainShellDestination>? opened,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mainNavigationSettingsRepositoryProvider.overrideWithValue(repository),
        mainDestinationRouteFactoryProvider.overrideWithValue((destination) {
          opened?.add(destination);
          return MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              key: ValueKey('opened-${destination.name}'),
              appBar: AppBar(),
            ),
          );
        }),
      ],
      child: const LocalizedTestApp(home: NavigationManagementPage()),
    ),
  );
  await tester.pumpAndSettle();
}

final class _FakeMainNavigationSettingsRepository
    implements MainNavigationSettingsRepository {
  _FakeMainNavigationSettingsRepository({
    MainNavigationSettings? settings,
    this.failOnSave = false,
    this.saveCompleter,
    this.loadCompleter,
  }) : _settings = settings ?? MainNavigationSettings.defaults();

  MainNavigationSettings _settings;
  final bool failOnSave;
  final Completer<void>? saveCompleter;
  final Completer<void>? loadCompleter;
  final List<MainNavigationSettings> savedSettings = <MainNavigationSettings>[];

  @override
  Future<MainNavigationSettings> load() async {
    await loadCompleter?.future;
    return _settings;
  }

  @override
  Future<void> save(MainNavigationSettings settings) async {
    if (failOnSave) {
      throw StateError('save failed');
    }
    await saveCompleter?.future;
    savedSettings.add(settings);
    _settings = settings;
  }
}
