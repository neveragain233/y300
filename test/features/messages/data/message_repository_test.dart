import 'package:y300/features/messages/data/private_message_compose_repository_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamibo_forum_client/yamibo_forum_client.dart' as forum;
import 'package:y300/features/messages/data/message_repository_provider.dart';

void main() {
  test('package-backed repository loads notifications and messages', () async {
    final network = _MessageNetwork();
    final client = forum.YamiboForumClientBuilder(
      config: forum.ForumClientConfig(
        siteOrigin: Uri.parse('https://bbs.yamibo.com'),
        apiOrigin: Uri.parse('https://api.yamibo.com/mobile/index.php'),
      ),
      network: network,
    ).buildStandardClient();
    var open = true;
    final repository = ClientMessageRepository(client, channelOpen: () => open);

    final notifications = await repository.loadNotifications(
      const forum.ForumNotificationQuery(),
    );
    final messages = await repository.loadMessages(
      const forum.ForumPrivateMessageQuery(),
    );

    expect(notifications.failureOrNull, isNull);
    expect(messages.failureOrNull, isNull);
    open = false;
    final compose = ClientPrivateMessageComposeRepository(
      client,
      channelOpen: () => open,
    );
    expect(
      (await repository.loadMessages(const forum.ForumPrivateMessageQuery()))
          .failureOrNull
          ?.code,
      'message_channel_disabled',
    );
    expect(
      (await repository.loadNotifications(const forum.ForumNotificationQuery()))
          .failureOrNull
          ?.code,
      'message_channel_disabled',
    );
    expect(
      (await compose.loadFriends(const forum.ForumFriendDirectoryQuery()))
          .failureOrNull
          ?.code,
      'message_channel_disabled',
    );
    expect(
      await compose.sendBatch(
        forum.ForumPrivateMessageBatchSubmission(
          usernames: ['member'],
          message: 'fixture',
        ),
      ),
      isA<forum.DataCommandNotSent<forum.ForumPrivateMessageBatchReceipt>>(),
    );
    expect(
      await repository.send(
        const forum.ForumPrivateMessageSubmission(
          recipient: forum.ForumPrivateMessageRecipient.username('member'),
          message: 'fixture',
        ),
      ),
      isA<forum.DataCommandNotSent<forum.ForumPrivateMessageReceipt>>(),
    );
    expect(network.modules, ['mynotelist', 'mypm']);
    expect(notifications.dataOrNull!.items.single.id, 'notice-1');
    expect(notifications.dataOrNull!.items.single.authorName, 'Alice');
    expect(messages.dataOrNull!.items.single.messageId, 'pm-1');
    expect(messages.dataOrNull!.items.single.fromUserName, 'Bob');
  });
}

final class _MessageNetwork implements forum.ForumClientNetwork {
  final modules = <String>[];

  @override
  Future<forum.ForumTransportResult<forum.ForumResponse<Object?>>> send(
    forum.ForumRequest request,
  ) async {
    final module = request.uri.queryParameters['module'] ?? '';
    modules.add(module);
    final variables = switch (module) {
      'mynotelist' => <String, Object?>{
        'count': '1',
        'page': '1',
        'perpage': '20',
        'list': <Object?>[
          <String, Object?>{
            'id': 'notice-1',
            'type': 'post',
            'new': '1',
            'authorid': '10',
            'author': 'Alice',
            'note': '<a href="thread-1-1-1.html">reply</a>',
            'dateline': '1767225600',
          },
        ],
      },
      'mypm' => <String, Object?>{
        'count': '1',
        'page': '1',
        'perpage': '20',
        'list': <Object?>[
          <String, Object?>{
            'pmid': 'pm-1',
            'plid': 'conversation-1',
            'isnew': '1',
            'subject': 'Hello',
            'msgfromid': '11',
            'msgfrom': 'Bob',
            'touid': '12',
            'tousername': 'Carol',
            'message': 'preview',
            'vdateline': '2026-01-01 12:00',
          },
        ],
      },
      _ => <String, Object?>{'list': <Object?>[]},
    };
    return forum.ForumTransportSuccess(
      forum.ForumResponse<Object?>(
        uri: request.uri,
        statusCode: 200,
        headers: const {},
        body: <String, Object?>{
          'Version': '4',
          'Charset': 'utf-8',
          'Variables': variables,
        },
      ),
    );
  }
}
