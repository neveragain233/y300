import 'dart:convert';

import 'package:y300/features/library_shared/domain/models/reader_corner_dock_side.dart';

/// 漫画阅读器章尾评论悬浮按钮的停靠偏好。
final class ComicChapterCommentDockPreferences {
  const ComicChapterCommentDockPreferences({
    this.enabled = true,
    this.side = ReaderCornerDockSide.right,
  });

  final bool enabled;
  final ReaderCornerDockSide side;

  ComicChapterCommentDockPreferences copyWith({
    bool? enabled,
    ReaderCornerDockSide? side,
  }) => ComicChapterCommentDockPreferences(
    enabled: enabled ?? this.enabled,
    side: side ?? this.side,
  );

  static ComicChapterCommentDockPreferences decode(String? raw) {
    if (raw == null) {
      return const ComicChapterCommentDockPreferences();
    }
    try {
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic> || data['schemaVersion'] != 1) {
        return const ComicChapterCommentDockPreferences();
      }
      return ComicChapterCommentDockPreferences(
        enabled: data['enabled'] is bool ? data['enabled'] as bool : true,
        side: data['side'] == ReaderCornerDockSide.left.name
            ? ReaderCornerDockSide.left
            : ReaderCornerDockSide.right,
      );
    } on FormatException {
      return const ComicChapterCommentDockPreferences();
    }
  }

  String encode() => jsonEncode(<String, Object>{
    'schemaVersion': 1,
    'enabled': enabled,
    'side': side.name,
  });
}
