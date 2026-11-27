import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:y300/app/settings/app_appearance_controller.dart';
import 'package:y300/app/settings/app_appearance_settings.dart';
import 'package:y300/app/settings/app_appearance_settings_repository.dart';
import 'package:y300/app/settings/app_glass_level.dart';
import 'package:y300/app/settings/app_navigation_bar_style.dart';
import 'package:y300/app/settings/app_navigation_lens_motion.dart';
import 'package:y300/app/theme/app_theme_family.dart';
import 'package:y300/core/config/app_storage_keys.dart';
import 'package:y300/core/preferences/preference_key_names.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedPrefsAppAppearanceSettingsRepository', () {
    test(
      'defaults to warm paper and light when no preference is stored',
      () async {
        SharedPreferences.setMockInitialValues({});
        final repository = SharedPrefsAppAppearanceSettingsRepository();

        final settings = await repository.load();

        expect(settings.themeFamily, AppThemeFamily.warmPaper);
        expect(settings.brightnessPreference, AppBrightnessPreference.light);
        expect(settings.languagePreference, AppLanguage.system);
        expect(settings.navigationBarStyle, AppNavigationBarStyle.immersive);
        expect(settings.navigationSwipeEnabled, isTrue);
        expect(settings.glassLevel, AppGlassLevel.standard);
        expect(
          settings.navigationLensMotion,
          AppNavigationLensMotion.followPress,
        );
        expect(settings.eInkMode, isFalse);
        expect(settings.eInkCornerButtons, isTrue);
        expect(settings.eInkEdgeTapPaging, isFalse);
        expect(settings.eInkVerticalSwipePaging, isFalse);
      },
    );

    test('saves and loads runtime e-ink switches', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPrefsAppAppearanceSettingsRepository();

      for (final eInkMode in [true, false]) {
        for (final edgeTap in [true, false]) {
          await repository.save(
            AppAppearanceSettings(
              eInkMode: eInkMode,
              eInkCornerButtons: !edgeTap,
              eInkEdgeTapPaging: edgeTap,
              eInkVerticalSwipePaging: eInkMode && edgeTap,
              languagePreference: AppLanguage.system,
            ),
          );
          final settings = await repository.load();
          expect(settings.eInkMode, eInkMode);
          expect(settings.eInkCornerButtons, !edgeTap);
          expect(settings.eInkEdgeTapPaging, edgeTap);
          expect(settings.eInkVerticalSwipePaging, eInkMode && edgeTap);
        }
      }
    });

    test('old snapshot without e-ink fields defaults to full mode', () async {
      SharedPreferences.setMockInitialValues({
        PreferenceKeyNames.appAppearanceSnapshotV1:
            '{"version":1,"source":"preset","family":"moonWhite",'
            '"brightness":"light","language":"system"}',
      });
      final settings = await SharedPrefsAppAppearanceSettingsRepository()
          .load();
      expect(settings.eInkMode, isFalse);
      expect(settings.eInkCornerButtons, isTrue);
      expect(settings.eInkEdgeTapPaging, isFalse);
      expect(settings.eInkVerticalSwipePaging, isFalse);
    });

    test('saves and loads every glass level', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPrefsAppAppearanceSettingsRepository();

      for (final level in AppGlassLevel.values) {
        await repository.save(
          AppAppearanceSettings(
            glassLevel: level,
            languagePreference: AppLanguage.system,
          ),
        );
        expect((await repository.load()).glassLevel, level);
      }
    });

    test('saves and loads navigation style and swipe preference', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPrefsAppAppearanceSettingsRepository();

      for (final style in AppNavigationBarStyle.values) {
        for (final swipe in [true, false]) {
          await repository.save(
            AppAppearanceSettings(
              navigationBarStyle: style,
              navigationSwipeEnabled: swipe,
              languagePreference: AppLanguage.system,
            ),
          );
          final settings = await repository.load();
          expect(settings.navigationBarStyle, style);
          expect(settings.navigationSwipeEnabled, swipe);
        }
      }
    });

    test(
      'snapshot without navigation fields keeps immersive and swipe defaults',
      () async {
        SharedPreferences.setMockInitialValues({
          PreferenceKeyNames.appAppearanceSnapshotV1:
              '{"version":1,"source":"preset","family":"moonWhite",'
              '"brightness":"dark","language":"traditionalChinese"}',
        });
        final settings = await SharedPrefsAppAppearanceSettingsRepository()
            .load();

        expect(settings.themeFamily, AppThemeFamily.moonWhite);
        expect(settings.brightnessPreference, AppBrightnessPreference.dark);
        expect(settings.languagePreference, AppLanguage.traditionalChinese);
        expect(settings.navigationBarStyle, AppNavigationBarStyle.immersive);
        expect(settings.navigationSwipeEnabled, isTrue);
      },
    );

    test(
      'saves and loads all theme families and brightness preferences',
      () async {
        SharedPreferences.setMockInitialValues({});
        final repository = SharedPrefsAppAppearanceSettingsRepository();

        for (final family in AppThemeFamily.values) {
          for (final preference in AppBrightnessPreference.values) {
            await repository.save(
              AppAppearanceSettings(
                themeFamily: family,
                brightnessPreference: preference,
                languagePreference: AppLanguage.system,
              ),
            );
            final settings = await repository.load();
            expect(settings.themeFamily, family);
            expect(settings.brightnessPreference, preference);
          }
        }
      },
    );

    test('saves and loads both lens motions and rounds them back', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPrefsAppAppearanceSettingsRepository();

      for (final motion in AppNavigationLensMotion.values) {
        await repository.save(
          AppAppearanceSettings(
            navigationLensMotion: motion,
            languagePreference: AppLanguage.system,
          ),
        );
        expect((await repository.load()).navigationLensMotion, motion);
      }
    });

    test(
      'missing, unknown and damaged lens motion fall back to follow press',
      () async {
        for (final snapshot in <String>[
          '{"version":1,"source":"preset","family":"moonWhite",'
              '"brightness":"dark","language":"system"}',
          '{"version":1,"source":"preset","family":"moonWhite",'
              '"brightness":"dark","language":"system","lensMotion":"future"}',
          '{"version":1,"source":"preset","family":"moonWhite",'
              '"brightness":"dark","language":"system","lensMotion":3}',
        ]) {
          SharedPreferences.setMockInitialValues({
            PreferenceKeyNames.appAppearanceSnapshotV1: snapshot,
          });
          final settings = await SharedPrefsAppAppearanceSettingsRepository()
              .load();
          expect(
            settings.navigationLensMotion,
            AppNavigationLensMotion.followPress,
            reason: snapshot,
          );
        }

        SharedPreferences.setMockInitialValues({
          PreferenceKeyNames.appAppearanceSnapshotV1: '{not json',
          PreferenceKeyNames.appThemeFamily: 'plumPurple',
        });
        final damaged = await SharedPrefsAppAppearanceSettingsRepository()
            .load();
        expect(
          damaged.navigationLensMotion,
          AppNavigationLensMotion.followPress,
        );
        expect(damaged.themeFamily, AppThemeFamily.plumPurple);
      },
    );

    test('saves and loads all app language preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPrefsAppAppearanceSettingsRepository();

      for (final language in AppLanguage.values) {
        await repository.save(
          AppAppearanceSettings(
            brightnessPreference: AppBrightnessPreference.light,
            languagePreference: language,
          ),
        );
        final settings = await repository.load();
        expect(settings.languagePreference, language);
      }
    });

    test(
      'falls back to warm paper and light for unknown stored values',
      () async {
        SharedPreferences.setMockInitialValues({
          PreferenceKeyNames.appThemeFamily: 'future_family',
          AppStorageKeys.appThemePreference: 'future_theme',
        });
        final repository = SharedPrefsAppAppearanceSettingsRepository();

        final settings = await repository.load();

        expect(settings.themeFamily, AppThemeFamily.warmPaper);
        expect(settings.brightnessPreference, AppBrightnessPreference.light);
      },
    );

    test('falls back to system language for unknown stored value', () async {
      SharedPreferences.setMockInitialValues({
        PreferenceKeyNames.appLanguagePreference: 'future_language',
      });
      final repository = SharedPrefsAppAppearanceSettingsRepository();

      final settings = await repository.load();

      expect(settings.languagePreference, AppLanguage.system);
    });
  });

  group('AppAppearanceController', () {
    test(
      'updates state and persists family and brightness independently',
      () async {
        final repository = _FakeAppAppearanceSettingsRepository(
          settings: AppAppearanceSettings.defaults(),
        );
        final container = ProviderContainer(
          overrides: [
            appAppearanceSettingsRepositoryProvider.overrideWithValue(
              repository,
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(appAppearanceControllerProvider.future);
        await container
            .read(appAppearanceControllerProvider.notifier)
            .setThemeFamily(AppThemeFamily.moonWhite);
        await container
            .read(appAppearanceControllerProvider.notifier)
            .setBrightnessPreference(AppBrightnessPreference.dark);

        expect(
          container.read(appAppearanceControllerProvider).value!.themeFamily,
          AppThemeFamily.moonWhite,
        );
        expect(
          container
              .read(appAppearanceControllerProvider)
              .value!
              .brightnessPreference,
          AppBrightnessPreference.dark,
        );
        expect(repository.savedSettings, hasLength(2));
        expect(
          repository.savedSettings.last.themeFamily,
          AppThemeFamily.moonWhite,
        );
        expect(
          repository.savedSettings.last.brightnessPreference,
          AppBrightnessPreference.dark,
        );
      },
    );

    test('same preference is a no-op', () async {
      final repository = _FakeAppAppearanceSettingsRepository(
        settings: AppAppearanceSettings.defaults(),
      );
      final container = ProviderContainer(
        overrides: [
          appAppearanceSettingsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appAppearanceControllerProvider.future);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setBrightnessPreference(AppBrightnessPreference.light);

      expect(repository.savedSettings, isEmpty);
    });

    test('updates language state and persists the selected language', () async {
      final repository = _FakeAppAppearanceSettingsRepository(
        settings: AppAppearanceSettings.defaults(),
      );
      final container = ProviderContainer(
        overrides: [
          appAppearanceSettingsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appAppearanceControllerProvider.future);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setLanguagePreference(AppLanguage.traditionalChinese);

      expect(
        container
            .read(appAppearanceControllerProvider)
            .value!
            .languagePreference,
        AppLanguage.traditionalChinese,
      );
      expect(
        repository.savedSettings.single.languagePreference,
        AppLanguage.traditionalChinese,
      );
    });

    test('persists navigation style and swipe independently', () async {
      final repository = _FakeAppAppearanceSettingsRepository(
        settings: AppAppearanceSettings.defaults(),
      );
      final container = ProviderContainer(
        overrides: [
          appAppearanceSettingsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appAppearanceControllerProvider.future);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setNavigationBarStyle(AppNavigationBarStyle.legacy);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setNavigationSwipeEnabled(false);

      expect(
        container
            .read(appAppearanceControllerProvider)
            .value!
            .navigationBarStyle,
        AppNavigationBarStyle.legacy,
      );
      expect(
        container
            .read(appAppearanceControllerProvider)
            .value!
            .navigationSwipeEnabled,
        isFalse,
      );
      expect(repository.savedSettings, hasLength(2));
      expect(
        repository.savedSettings.last.navigationBarStyle,
        AppNavigationBarStyle.legacy,
      );
      expect(repository.savedSettings.last.navigationSwipeEnabled, isFalse);
    });

    test('persists the glass level independently', () async {
      final repository = _FakeAppAppearanceSettingsRepository(
        settings: AppAppearanceSettings.defaults(),
      );
      final container = ProviderContainer(
        overrides: [
          appAppearanceSettingsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appAppearanceControllerProvider.future);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setGlassLevel(AppGlassLevel.enhanced);

      expect(
        container.read(appAppearanceControllerProvider).value!.glassLevel,
        AppGlassLevel.enhanced,
      );
      expect(
        repository.savedSettings.single.glassLevel,
        AppGlassLevel.enhanced,
      );
    });

    test('navigation save failure rolls back state and rethrows', () async {
      final repository = _FakeAppAppearanceSettingsRepository(
        settings: AppAppearanceSettings.defaults(),
        failOnSave: true,
      );
      final container = ProviderContainer(
        overrides: [
          appAppearanceSettingsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appAppearanceControllerProvider.future);
      await expectLater(
        container
            .read(appAppearanceControllerProvider.notifier)
            .setNavigationBarStyle(AppNavigationBarStyle.legacy),
        throwsStateError,
      );
      await expectLater(
        container
            .read(appAppearanceControllerProvider.notifier)
            .setNavigationSwipeEnabled(false),
        throwsStateError,
      );
      final settings = container.read(appAppearanceControllerProvider).value!;
      expect(settings.navigationBarStyle, AppNavigationBarStyle.immersive);
      expect(settings.navigationSwipeEnabled, isTrue);
    });

    test('persists the lens motion independently', () async {
      final repository = _FakeAppAppearanceSettingsRepository(
        settings: AppAppearanceSettings.defaults(),
      );
      final container = ProviderContainer(
        overrides: [
          appAppearanceSettingsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appAppearanceControllerProvider.future);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setNavigationLensMotion(AppNavigationLensMotion.fromSelection);

      expect(
        container
            .read(appAppearanceControllerProvider)
            .value!
            .navigationLensMotion,
        AppNavigationLensMotion.fromSelection,
      );
      expect(
        repository.savedSettings.single.navigationLensMotion,
        AppNavigationLensMotion.fromSelection,
      );
    });

    test(
      'reset appearance keeps language and account-independent data',
      () async {
        final repository = _FakeAppAppearanceSettingsRepository(
          settings: AppAppearanceSettings.defaults().copyWith(
            themeFamily: AppThemeFamily.plumPurple,
            brightnessPreference: AppBrightnessPreference.dark,
            glassLevel: AppGlassLevel.enhanced,
            navigationBarStyle: AppNavigationBarStyle.legacy,
            navigationSwipeEnabled: false,
            navigationLensMotion: AppNavigationLensMotion.fromSelection,
            eInkMode: true,
            eInkCornerButtons: false,
            eInkEdgeTapPaging: true,
            eInkVerticalSwipePaging: true,
            languagePreference: AppLanguage.traditionalChinese,
          ),
        );
        final container = ProviderContainer(
          overrides: [
            appAppearanceSettingsRepositoryProvider.overrideWithValue(
              repository,
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(appAppearanceControllerProvider.future);
        await container
            .read(appAppearanceControllerProvider.notifier)
            .resetAppearance();

        final settings = container.read(appAppearanceControllerProvider).value!;
        expect(settings.themeFamily, AppThemeFamily.warmPaper);
        expect(settings.brightnessPreference, AppBrightnessPreference.light);
        expect(settings.glassLevel, AppGlassLevel.standard);
        expect(settings.navigationBarStyle, AppNavigationBarStyle.immersive);
        expect(settings.navigationSwipeEnabled, isTrue);
        expect(
          settings.navigationLensMotion,
          AppNavigationLensMotion.followPress,
        );
        expect(settings.eInkMode, isTrue);
        expect(settings.eInkCornerButtons, isFalse);
        expect(settings.eInkEdgeTapPaging, isTrue);
        expect(settings.eInkVerticalSwipePaging, isTrue);
        expect(settings.languagePreference, AppLanguage.traditionalChinese);
        expect(
          repository.savedSettings.single.languagePreference,
          AppLanguage.traditionalChinese,
        );
      },
    );

    test('persists the runtime e-ink switches independently', () async {
      final repository = _FakeAppAppearanceSettingsRepository(
        settings: AppAppearanceSettings.defaults(),
      );
      final container = ProviderContainer(
        overrides: [
          appAppearanceSettingsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appAppearanceControllerProvider.future);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setEInkMode(true);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setEInkCornerButtons(false);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setEInkEdgeTapPaging(true);
      await container
          .read(appAppearanceControllerProvider.notifier)
          .setEInkVerticalSwipePaging(true);

      final settings = container.read(appAppearanceControllerProvider).value!;
      expect(settings.eInkMode, isTrue);
      expect(settings.eInkCornerButtons, isFalse);
      expect(settings.eInkEdgeTapPaging, isTrue);
      expect(settings.eInkVerticalSwipePaging, isTrue);
      expect(repository.savedSettings, hasLength(4));
      expect(repository.savedSettings.first.eInkMode, isTrue);
      expect(repository.savedSettings[1].eInkCornerButtons, isFalse);
      expect(repository.savedSettings[2].eInkEdgeTapPaging, isTrue);
      expect(repository.savedSettings.last.eInkVerticalSwipePaging, isTrue);
    });

    test('save failure rolls back state and rethrows', () async {
      final repository = _FakeAppAppearanceSettingsRepository(
        settings: AppAppearanceSettings.defaults(),
        failOnSave: true,
      );
      final container = ProviderContainer(
        overrides: [
          appAppearanceSettingsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appAppearanceControllerProvider.future);

      await expectLater(
        container
            .read(appAppearanceControllerProvider.notifier)
            .setThemeFamily(AppThemeFamily.moonWhite),
        throwsStateError,
      );
      expect(
        container.read(appAppearanceControllerProvider).value!.themeFamily,
        AppThemeFamily.warmPaper,
      );
    });

    test('language save failure rolls back state and rethrows', () async {
      final repository = _FakeAppAppearanceSettingsRepository(
        settings: AppAppearanceSettings.defaults(),
        failOnSave: true,
      );
      final container = ProviderContainer(
        overrides: [
          appAppearanceSettingsRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appAppearanceControllerProvider.future);

      await expectLater(
        container
            .read(appAppearanceControllerProvider.notifier)
            .setLanguagePreference(AppLanguage.traditionalChinese),
        throwsStateError,
      );
      expect(
        container
            .read(appAppearanceControllerProvider)
            .value!
            .languagePreference,
        AppLanguage.system,
      );
    });
  });
}

class _FakeAppAppearanceSettingsRepository
    implements AppAppearanceSettingsRepository {
  _FakeAppAppearanceSettingsRepository({
    required AppAppearanceSettings settings,
    this.failOnSave = false,
  }) : _settings = settings;

  AppAppearanceSettings _settings;
  final bool failOnSave;
  final savedSettings = <AppAppearanceSettings>[];

  @override
  Future<AppAppearanceSettings> load() async {
    return _settings;
  }

  @override
  Future<void> save(AppAppearanceSettings settings) async {
    if (failOnSave) {
      throw StateError('save failed');
    }
    savedSettings.add(settings);
    _settings = settings;
  }
}
