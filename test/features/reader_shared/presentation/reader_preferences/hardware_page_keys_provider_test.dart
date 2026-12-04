import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:y300/core/eink/eink_hardware_page_keys.dart';
import 'package:y300/core/preferences/preference_keys.dart';
import 'package:y300/core/preferences/preferences_providers.dart';
import 'package:y300/features/reader_shared/presentation/reader_preferences/hardware_page_keys_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('hardware page keys default off and persist the toggle', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      await container.read(hardwarePageKeysEnabledProvider.future),
      isFalse,
    );

    await container
        .read(hardwarePageKeysEnabledProvider.notifier)
        .setEnabled(true);

    expect(container.read(hardwarePageKeysEnabledProvider).value, isTrue);
    final stored = await container
        .read(preferencesStoreProvider)
        .read(PreferenceKeys.readerHardwarePageKeys);
    expect(stored, isTrue);
  });

  test(
    'hardware page key direction defaults fixed and persists updates',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        await container.read(hardwarePageKeyDirectionModeProvider.future),
        HardwarePageKeyDirectionMode.fixed,
      );

      await container
          .read(hardwarePageKeyDirectionModeProvider.notifier)
          .setMode(HardwarePageKeyDirectionMode.followReadingMode);

      expect(
        container.read(hardwarePageKeyDirectionModeProvider).value,
        HardwarePageKeyDirectionMode.followReadingMode,
      );
      final stored = await container
          .read(preferencesStoreProvider)
          .read(PreferenceKeys.readerHardwarePageKeyDirection);
      expect(
        stored,
        HardwarePageKeyDirectionMode.followReadingMode.storageValue,
      );
    },
  );

  test('HardwarePageKeyDirectionMode.fromStorage falls back to fixed', () {
    expect(
      HardwarePageKeyDirectionMode.fromStorage(null),
      HardwarePageKeyDirectionMode.fixed,
    );
    expect(
      HardwarePageKeyDirectionMode.fromStorage('unknown'),
      HardwarePageKeyDirectionMode.fixed,
    );
    expect(
      HardwarePageKeyDirectionMode.fromStorage('follow_reading_mode'),
      HardwarePageKeyDirectionMode.followReadingMode,
    );
  });

  test('resolveHardwarePageKeyForward adapts only in RTL follow mode', () {
    for (final isRtl in [false, true]) {
      expect(
        resolveHardwarePageKeyForward(
          direction: HardwarePageKeyDirection.previous,
          mode: HardwarePageKeyDirectionMode.fixed,
          isRtlReadingMode: isRtl,
        ),
        isFalse,
      );
      expect(
        resolveHardwarePageKeyForward(
          direction: HardwarePageKeyDirection.next,
          mode: HardwarePageKeyDirectionMode.fixed,
          isRtlReadingMode: isRtl,
        ),
        isTrue,
      );
    }
    expect(
      resolveHardwarePageKeyForward(
        direction: HardwarePageKeyDirection.previous,
        mode: HardwarePageKeyDirectionMode.followReadingMode,
        isRtlReadingMode: false,
      ),
      isFalse,
    );
    expect(
      resolveHardwarePageKeyForward(
        direction: HardwarePageKeyDirection.next,
        mode: HardwarePageKeyDirectionMode.followReadingMode,
        isRtlReadingMode: false,
      ),
      isTrue,
    );
    expect(
      resolveHardwarePageKeyForward(
        direction: HardwarePageKeyDirection.previous,
        mode: HardwarePageKeyDirectionMode.followReadingMode,
        isRtlReadingMode: true,
      ),
      isTrue,
    );
    expect(
      resolveHardwarePageKeyForward(
        direction: HardwarePageKeyDirection.next,
        mode: HardwarePageKeyDirectionMode.followReadingMode,
        isRtlReadingMode: true,
      ),
      isFalse,
    );
  });
}
