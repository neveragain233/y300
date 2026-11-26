import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';

final _userId = RegExp(r'^[1-9]\d*$');

List<ForumNotificationItem> visibleNotifications(
  List<ForumNotificationItem> items,
  Set<String> blocked,
) => blocked.isEmpty
    ? items
    : [
        for (final item in items)
          if (!_userId.hasMatch(item.authorId) ||
              !blocked.contains(item.authorId))
            item,
      ];
