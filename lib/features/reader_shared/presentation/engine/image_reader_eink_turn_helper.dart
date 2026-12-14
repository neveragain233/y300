import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/eink/eink_hardware_page_keys.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/core/eink/eink_page_ripple.dart';
import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/features/library_shared/presentation/reader/reader.dart';
import 'package:y300/features/reader_shared/domain/reader_preferences/reader_preferences.dart';

/// 按硬件键方向策略与当前阅读模式，将物理翻页键解析为逻辑前进/后退。
///
/// 纵向模式保持不变；“从右到左”分页模式在 [HardwarePageKeyDirectionMode.followReadingMode]
/// 下反转为上键下一页、下键上一页。
bool resolveImageReaderHardwareKeyForward({
  required HardwarePageKeyDirection direction,
  required HardwarePageKeyDirectionMode directionMode,
  required ReaderPreferences? preferences,
}) {
  return resolveHardwarePageKeyForward(
    direction: direction,
    mode: directionMode,
    isRtlReadingMode: preferences?.readerMode == ReaderModePreference.rtl,
  );
}

/// 滚动控制器沿指定方向是否还能继续滚动（[direction] < 0 表示向上）。
bool canScrollImageReaderVertically(
  ScrollController scrollController,
  int direction,
) {
  if (!scrollController.hasClients) {
    return false;
  }
  final position = scrollController.position;
  if (!position.hasContentDimensions || !position.hasViewportDimension) {
    return false;
  }
  const epsilon = 0.5;
  return direction < 0
      ? position.pixels > position.minScrollExtent + epsilon
      : position.pixels < position.maxScrollExtent - epsilon;
}

/// 供硬件键入口判断当前沿指定物理按键方向是否还能在章内翻动。
bool canImageReaderHardwarePage({
  required HardwarePageKeyDirection direction,
  required HardwarePageKeyDirectionMode directionMode,
  required ReaderPreferences? preferences,
  required bool isVertical,
  required ScrollController scrollController,
  required int? Function() currentPagedPage,
  required int pagedPageCount,
  bool canResetZoom = false,
}) {
  if (preferences == null) {
    return false;
  }
  final forward = resolveImageReaderHardwareKeyForward(
    direction: direction,
    directionMode: directionMode,
    preferences: preferences,
  );
  if (isVertical) {
    return canScrollImageReaderVertically(scrollController, forward ? 1 : -1);
  }
  if (canResetZoom) {
    return true;
  }
  final page = currentPagedPage();
  if (page == null) {
    return false;
  }
  return forward ? page < pagedPageCount - 1 : page > 0;
}

/// 图片阅读器分页切页：墨水屏下先有界等待 EPDC 水波纹写入再瞬切，普通模式按动效偏好滚动。
void animateOrJumpImageReaderPage({
  required BuildContext context,
  required WidgetRef ref,
  required PageController controller,
  required int target,
  required bool forward,
  required bool supportsEffects,
  required ReaderPreferences preferences,
  required bool Function() canCommit,
}) {
  if (AppMotion.reduceMotion(context)) {
    if (EInkModeScope.of(context)) {
      final physicalReverse =
          (preferences.readerMode == ReaderModePreference.rtl) !=
          (Directionality.of(context) == TextDirection.rtl);
      unawaited(
        jumpImageReaderPageWithRipple(
          ref: ref,
          controller: controller,
          target: target,
          forward: resolveEInkPageRippleForward(
            forward: forward,
            reverse: physicalReverse,
          ),
          canCommit: canCommit,
        ),
      );
      return;
    }
    controller.jumpToPage(target);
    return;
  }
  if (!supportsEffects) {
    unawaited(
      controller.animateToPage(
        target,
        duration: ReaderPagedTurnMotion.animationDuration,
        curve: ReaderPagedTurnMotion.animationCurve,
      ),
    );
    return;
  }
  unawaited(
    controller.animateToPage(
      target,
      duration: ReaderPageMotion.duration(
        preferences.pageEffect,
        preferences.pageSpeed,
      ),
      curve: ReaderPageMotion.curve(preferences.pageEffect),
    ),
  );
}

/// 墨水屏横向分页切页：先有界等待宿主写入 EPDC 水波纹指令，再在当前控制器仍有效时瞬切。
Future<void> jumpImageReaderPageWithRipple({
  required WidgetRef ref,
  required PageController controller,
  required int target,
  required bool forward,
  required bool Function() canCommit,
}) async {
  await ref
      .read(einkPageRippleServiceProvider)
      .triggerPageRippleBounded(forward: forward);
  if (!canCommit() || !controller.hasClients) {
    return;
  }
  controller.jumpToPage(target);
}
