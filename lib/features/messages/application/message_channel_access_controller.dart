import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/preferences/preference_keys.dart';
import 'package:y300/core/preferences/preferences_providers.dart';

final messageChannelAccessProvider =
    AsyncNotifierProvider<MessageChannelAccessController, bool>(
      MessageChannelAccessController.new,
    );

// 偏好读取和写入期间关闭入口，防止冷启动提前消费未读提醒。
final messageChannelDisabledProvider = Provider<bool>(
  (ref) => ref.watch(messageChannelAccessProvider).asData?.value ?? true,
);

class MessageChannelAccessController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async =>
      await ref
          .watch(preferencesStoreProvider)
          .read(PreferenceKeys.messageChannelDisabled) ??
      false;

  Future<void> setDisabled(bool disabled) async {
    final previous = state.asData;
    if (previous == null || previous.value == disabled) return;
    state = const AsyncLoading();
    try {
      await ref
          .read(preferencesStoreProvider)
          .write(PreferenceKeys.messageChannelDisabled, disabled);
      state = AsyncData(disabled);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }
}
