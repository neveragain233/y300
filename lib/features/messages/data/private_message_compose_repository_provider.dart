import 'package:y300/features/messages/data/message_channel_failure.dart';
import 'package:y300/features/messages/application/message_channel_access_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamibo_forum_client/yamibo_forum_client.dart';
import 'package:y300/core/network/yamibo_forum_client_provider.dart';
import 'package:y300/features/messages/domain/private_message_compose_repository.dart';

final privateMessageComposeRepositoryProvider =
    Provider<PrivateMessageComposeRepository>(
      (ref) => ClientPrivateMessageComposeRepository(
        ref.watch(yamiboForumClientProvider),
        channelOpen: () =>
            ref.mounted && !ref.read(messageChannelDisabledProvider),
      ),
    );

final class ClientPrivateMessageComposeRepository
    implements PrivateMessageComposeRepository {
  const ClientPrivateMessageComposeRepository(
    this._client, {
    required this.channelOpen,
  });
  final bool Function() channelOpen;

  final YamiboForumClient _client;

  @override
  Future<FriendDirectoryRead> loadFriends(ForumFriendDirectoryQuery query) =>
      channelOpen() ? _client.loadFriends(query) : disabledMessageRead();

  @override
  Future<DataCommandResult<ForumPrivateMessageBatchReceipt>> sendBatch(
    ForumPrivateMessageBatchSubmission submission,
  ) => channelOpen()
      ? _client.sendPrivateMessageBatch(submission)
      : disabledMessageCommand();
}
