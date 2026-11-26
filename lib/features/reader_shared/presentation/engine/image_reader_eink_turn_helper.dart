import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/core/eink/eink_page_ripple.dart';
import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/features/library_shared/presentation/reader/reader.dart';
import 'package:y300/features/reader_shared/domain/reader_preferences/reader_preferences.dart';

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
      unawaited(
        jumpImageReaderPageWithRipple(
          ref: ref,
          controller: controller,
          target: target,
          forward: forward,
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
