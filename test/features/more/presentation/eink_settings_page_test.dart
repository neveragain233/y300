import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:y300/app/settings/app_appearance_controller.dart';
import 'package:y300/app/theme/app_theme_palette.dart';
import 'package:y300/app/y300_app.dart';
import 'package:y300/core/eink/eink_hardware_page_keys.dart';
import 'package:y300/features/auth/application/auth_session_controller.dart';
import 'package:y300/features/more/presentation/eink_settings_page.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/hardware_page_keys_provider.dart';
import 'package:y300/shared/widgets/app_switch_row.dart';

import '../../../test_support/localized_test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets(
    'e-ink mode applies immediately and gates e-ink paging sub-switches',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionControllerProvider.overrideWith(_AnonymousSession.new),
          ],
          child: const Y300App(
            enableAppUpdatePrompt: false,
            home: EInkSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final modeSwitch = find.byKey(const Key('appearance-eink-mode-switch'));
      final cornerSwitch = find.byKey(const Key('eink-corner-buttons-switch'));
      final edgeSwitch = find.byKey(
        const Key('appearance-eink-edge-tap-switch'),
      );
      final swipeSwitch = find.byKey(const Key('eink-vertical-swipe-switch'));
      final hardwareSwitch = find.byKey(
        const Key('eink-hardware-page-keys-switch'),
      );
      final directionRow = find.byKey(
        const Key('eink-hardware-page-key-direction-select'),
      );

      expect(tester.widget<AppSwitchRow>(modeSwitch).value, isFalse);
      expect(tester.widget<AppSwitchRow>(cornerSwitch).value, isTrue);
      expect(tester.widget<AppSwitchRow>(cornerSwitch).onChanged, isNull);
      expect(tester.widget<AppSwitchRow>(edgeSwitch).onChanged, isNull);
      expect(tester.widget<AppSwitchRow>(swipeSwitch).onChanged, isNull);
      // 硬件键翻页不依赖墨水屏总开关，始终可切换；翻页键方向受硬件键翻页开关门控。
      expect(tester.widget<AppSwitchRow>(hardwareSwitch).onChanged, isNotNull);
      expect(find.text('保持不变（上键上一页，下键下一页）'), findsOneWidget);
      await tester.tap(directionRow);
      await tester.pumpAndSettle();
      expect(find.text('随模式变化'), findsNothing);

      await tester.tap(hardwareSwitch);
      await tester.pumpAndSettle();
      final pageContext = tester.element(
        find.byKey(const Key('eink-settings-page')),
      );
      final container = ProviderScope.containerOf(pageContext);
      expect(container.read(hardwarePageKeysEnabledProvider).value, isTrue);

      await tester.tap(directionRow);
      await tester.pumpAndSettle();
      await tester.tap(find.text('随模式变化').last);
      await tester.pumpAndSettle();
      expect(
        container.read(hardwarePageKeyDirectionModeProvider).value,
        HardwarePageKeyDirectionMode.followReadingMode,
      );
      expect(find.text('随模式变化（从右到左时上键下一页，下键上一页）'), findsOneWidget);

      await tester.tap(modeSwitch);
      await tester.pumpAndSettle();

      expect(
        Theme.of(pageContext).scaffoldBackgroundColor,
        AppThemePalette.eInk().scaffoldBackground,
      );
      expect(tester.widget<AppSwitchRow>(cornerSwitch).onChanged, isNotNull);
      expect(tester.widget<AppSwitchRow>(edgeSwitch).onChanged, isNotNull);
      expect(tester.widget<AppSwitchRow>(swipeSwitch).onChanged, isNotNull);

      await tester.tap(cornerSwitch);
      await tester.tap(edgeSwitch);
      await tester.tap(swipeSwitch);
      await tester.pumpAndSettle();

      final settings = container.read(appAppearanceControllerProvider).value!;
      expect(settings.eInkMode, isTrue);
      expect(settings.eInkCornerButtons, isFalse);
      expect(settings.eInkEdgeTapPaging, isTrue);
      expect(settings.eInkVerticalSwipePaging, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('e-ink settings page renders cleanly in localized host', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: LocalizedTestApp(home: EInkSettingsPage())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('eink-settings-page')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _AnonymousSession extends AuthSessionController {
  @override
  Future<AuthSessionViewState> build() async =>
      const AuthSessionViewState.signedOut();
}
