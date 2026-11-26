import 'package:flutter_test/flutter_test.dart';
import 'package:y300/features/messages/domain/notification_blacklist_filter.dart';

import '../support/message_test_repository.dart';

void main() {
  test('only canonical positive author IDs can be blocked', () {
    final ids = ['20', '21', '', '0', '020', '-1', ' 20'];
    final items = [
      for (final id in ids)
        notificationTestItem(
          'n$id',
          authorId: id,
          markup: '<a href="home.php?mod=space&uid=20">member</a>',
        ),
    ];
    expect(
      visibleNotifications(
        items,
        {...ids}..remove('21'),
      ).map((i) => i.authorId),
      ids.skip(1),
    );
  });
}
