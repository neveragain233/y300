import 'package:y300/features/messages/data/message_channel_failure.dart';
import 'package:y300/features/messages/application/message_channel_access_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamibo_forum_client/yamibo_forum_client.dart';
import 'package:y300/core/network/yamibo_forum_client_provider.dart';
import 'package:y300/features/messages/domain/message_repository.dart';

final messageRepositoryProvider = Provider<MessageRepository>(
  (ref) => ClientMessageRepository(
    ref.watch(yamiboForumClientProvider),
    channelOpen: () => ref.mounted && !ref.read(messageChannelDisabledProvider),
  ),
);

final class ClientMessageRepository implements MessageRepository {
  const ClientMessageRepository(this._client, {required this.channelOpen});
  final bool Function() channelOpen;
  final YamiboForumClient _client;

  @override
  Future<PrivateMessageRead> loadMessages(ForumPrivateMessageQuery query) =>
      channelOpen()
      ? _client.loadPrivateMessages(query)
      : disabledMessageRead();
  @override
  Future<NotificationRead> loadNotifications(ForumNotificationQuery query) =>
      channelOpen() ? _client.loadNotifications(query) : disabledMessageRead();
  @override
  Future<DataCommandResult<ForumPrivateMessageReceipt>> send(
    ForumPrivateMessageSubmission submission,
  ) => channelOpen()
      ? _client.sendPrivateMessage(submission)
      : disabledMessageCommand();
  @override
  Future<DataCommandResult<ForumNotificationIgnoreReceipt>> ignore(
    ForumNotificationIgnoreSubmission submission,
  ) => channelOpen()
      ? _client.ignoreNotifications(submission)
      : disabledMessageCommand();
}
