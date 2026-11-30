import 'package:flutter/material.dart';
import 'package:y300/features/reader_shared/domain/reader_preferences/reader_preferences.dart';

/// 解析有效阅读背景偏好；墨水屏下保留灰底以支持夜览中性深灰配色。
ReaderBackgroundPreference effectiveReaderBackgroundPreference(
  ReaderBackgroundPreference background, {
  required bool eInkMode,
}) {
  return background;
}

/// 解析阅读画布的有效背景。
///
/// 横向单页允许能力显式固定画布颜色；未固定时在纵向滚动与横向翻页模式下均使用
/// 用户保存的背景偏好（墨水屏模式下将灰底解析为 #222222 中性深灰夜览）。
Color resolveReaderBackground({
  required Color themeSurface,
  required ReaderBackgroundPreference background,
  required ReaderModePreference readerMode,
  Color? pagedCanvasColor,
  bool eInkMode = false,
}) {
  final effective = effectiveReaderBackgroundPreference(
    background,
    eInkMode: eInkMode,
  );
  final preferred = switch (effective) {
    ReaderBackgroundPreference.followTheme => themeSurface,
    ReaderBackgroundPreference.black => Colors.black,
    ReaderBackgroundPreference.white => Colors.white,
    ReaderBackgroundPreference.gray =>
      eInkMode ? const Color(0xFF222222) : const Color(0xFF202124),
  };
  if (readerMode == ReaderModePreference.vertical) {
    return preferred;
  }
  return pagedCanvasColor ?? preferred;
}
