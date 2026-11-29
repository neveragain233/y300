import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/preferences/preference_keys.dart';
import 'package:y300/core/preferences/preferences_providers.dart';
import 'package:y300/features/comic/domain/models/comic_chapter_comment_dock_preferences.dart';
import 'package:y300/features/library_shared/domain/models/reader_corner_dock_side.dart';

final comicChapterCommentDockControllerProvider =
    AsyncNotifierProvider<
      ComicChapterCommentDockController,
      ComicChapterCommentDockPreferences
    >(ComicChapterCommentDockController.new);

/// 漫画阅读器章尾评论悬浮按钮的开关与左右停靠侧持久化控制器。
final class ComicChapterCommentDockController
    extends AsyncNotifier<ComicChapterCommentDockPreferences> {
  Future<void> _writes = Future<void>.value();
  ComicChapterCommentDockPreferences _saved =
      const ComicChapterCommentDockPreferences();
  int _revision = 0;

  @override
  Future<ComicChapterCommentDockPreferences> build() async {
    final store = ref.watch(preferencesStoreProvider);
    try {
      final raw = await store.read(PreferenceKeys.comicChapterCommentDockV1);
      return _saved = ComicChapterCommentDockPreferences.decode(raw);
    } on Object {
      return _saved = const ComicChapterCommentDockPreferences();
    }
  }

  Future<bool> setEnabled(bool enabled) =>
      _update((current) => current.copyWith(enabled: enabled));

  Future<bool> setSide(ReaderCornerDockSide side) =>
      _update((current) => current.copyWith(side: side));

  Future<bool> _update(
    ComicChapterCommentDockPreferences Function(
      ComicChapterCommentDockPreferences,
    )
    transform,
  ) {
    final current = state.value;
    if (current == null) {
      return Future<bool>.value(false);
    }
    final next = transform(current);
    if (next.enabled == current.enabled && next.side == current.side) {
      return Future<bool>.value(true);
    }
    final store = ref.read(preferencesStoreProvider);
    final revision = ++_revision;
    state = AsyncData(next);
    final result = _writes.then((_) async {
      try {
        await store.write(
          PreferenceKeys.comicChapterCommentDockV1,
          next.encode(),
        );
        _saved = next;
        return true;
      } on Object {
        if (ref.mounted && revision == _revision) {
          state = AsyncData(_saved);
          return false;
        }
        return true;
      }
    });
    _writes = result.then<void>((_) {});
    return result;
  }
}
