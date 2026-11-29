import 'package:y300/shared/widgets/transient_feedback.dart';
import 'package:flutter/material.dart';
import 'package:y300/l10n/app_localizations.dart';

import 'forum_clipboard_link_policy.dart';

SnackBar buildForumClipboardLinkSnackBar({
  required BuildContext context,
  required ForumClipboardLinkKind kind,
  required VoidCallback onOpen,
  VoidCallback? onVisible,
  Widget Function(Widget content)? contentWrapper,
}) {
  final l10n = AppLocalizations.of(context);
  final label = switch (kind) {
    ForumClipboardLinkKind.thread => l10n.clipboardLinkFoundThread,
    ForumClipboardLinkKind.threadPost => l10n.clipboardLinkFoundPost,
    ForumClipboardLinkKind.forum => l10n.clipboardLinkFoundForum,
    ForumClipboardLinkKind.blog => l10n.clipboardLinkFoundBlog,
  };
  return TransientFeedbackStyle.capture(context).buildSnackBar(
    label,
    snackBarKey: UniqueKey(),
    duration: const Duration(seconds: 6),
    contentWrapper: (surface) => KeyedSubtree(
      key: const Key('forum-clipboard-link-notice'),
      child: contentWrapper?.call(surface) ?? surface,
    ),
    onVisible: onVisible,
    action: SnackBarAction(
      key: const Key('forum-clipboard-link-open'),
      label: l10n.clipboardLinkOpen,
      onPressed: onOpen,
    ),
  );
}
