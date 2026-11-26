import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/core/config/app_config.dart';
import 'package:y300/features/forum/presentation/webview/forum_webview_controller.dart';
import 'package:y300/features/messages/application/message_channel_access_controller.dart';
import 'package:y300/features/messages/presentation/widgets/message_channel_closed_page.dart';

bool isForumMessageUri(Uri uri) {
  if (uri.host != Uri.parse(AppConfig.siteBaseUrl).host ||
      uri.path != '/home.php') {
    return false;
  }
  final query = uri.queryParameters;
  return switch (query['mod']) {
    'space' => query['do'] == 'notice' || query['do'] == 'pm',
    'spacecp' => query['ac'] == 'pm',
    _ => false,
  };
}

/// 网页回退与站内导航共用消息通道偏好，关闭后卸载正在显示的消息网页。
class ForumWebViewMessageGuard extends ConsumerWidget {
  const ForumWebViewMessageGuard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mailbox = ref.watch(
      forumWebViewControllerProvider.select(
        (state) =>
            state.value != null && isForumMessageUri(state.value!.currentUri),
      ),
    );
    final disabled = ref.watch(messageChannelDisabledProvider);
    if (mailbox && disabled) {
      return const MessageChannelClosedPage();
    }
    return child;
  }
}
