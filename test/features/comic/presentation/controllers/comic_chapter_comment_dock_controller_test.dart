import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:y300/core/preferences/preference_key.dart';
import 'package:y300/core/preferences/preference_keys.dart';
import 'package:y300/core/preferences/preferences_providers.dart';
import 'package:y300/core/preferences/preferences_store.dart';
import 'package:y300/features/comic/domain/models/comic_chapter_comment_dock_preferences.dart';
import 'package:y300/features/comic/presentation/controllers/comic_chapter_comment_dock_controller.dart';
import 'package:y300/features/library_shared/domain/models/reader_corner_dock_side.dart';

class _FailingWriteStore implements PreferencesStore {
  String? stored;

  @override
  Future<bool> contains<T extends Object>(PreferenceKey<T> key) async =>
      stored != null;

  @override
  Future<T?> read<T extends Object>(PreferenceKey<T> key) async => stored as T?;

  @override
  Future<void> remove<T extends Object>(PreferenceKey<T> key) async {}

  @override
  Future<void> write<T extends Object>(PreferenceKey<T> key, T value) async {
    throw StateError('disk full');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test(
    'defaults to enabled right-side dock without touching reader prefs',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final prefs = await container.read(
        comicChapterCommentDockControllerProvider.future,
      );
      expect(prefs.enabled, isTrue);
      expect(prefs.side, ReaderCornerDockSide.right);
    },
  );

  test('persists enabled and side across container reloads', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(comicChapterCommentDockControllerProvider.future);
    final notifier = container.read(
      comicChapterCommentDockControllerProvider.notifier,
    );
    expect(await notifier.setEnabled(false), isTrue);
    expect(await notifier.setSide(ReaderCornerDockSide.left), isTrue);

    final reloadedContainer = ProviderContainer();
    addTearDown(reloadedContainer.dispose);
    final reloaded = await reloadedContainer.read(
      comicChapterCommentDockControllerProvider.future,
    );
    expect(reloaded.enabled, isFalse);
    expect(reloaded.side, ReaderCornerDockSide.left);
  });

  test('invalid or future snapshot falls back to defaults', () async {
    final storage = await SharedPreferences.getInstance();
    await storage.setString(
      PreferenceKeys.comicChapterCommentDockV1.name,
      jsonEncode(<String, Object>{
        'schemaVersion': 2,
        'enabled': false,
        'side': 'left',
      }),
    );
    expect(
      ComicChapterCommentDockPreferences.decode(
        storage.getString(PreferenceKeys.comicChapterCommentDockV1.name),
      ).enabled,
      isTrue,
    );
    expect(
      ComicChapterCommentDockPreferences.decode('{invalid').side,
      ReaderCornerDockSide.right,
    );
  });

  test('rolls back state and returns false when write fails', () async {
    final store = _FailingWriteStore();
    final container = ProviderContainer(
      overrides: [preferencesStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    await container.read(comicChapterCommentDockControllerProvider.future);
    final notifier = container.read(
      comicChapterCommentDockControllerProvider.notifier,
    );
    final saved = await notifier.setEnabled(false);

    expect(saved, isFalse);
    final current = container
        .read(comicChapterCommentDockControllerProvider)
        .value!;
    expect(current.enabled, isTrue);
    expect(current.side, ReaderCornerDockSide.right);
  });
}
