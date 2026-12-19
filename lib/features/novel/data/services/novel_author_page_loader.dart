import 'dart:async';

import 'package:y300/features/novel/domain/models/novel_thread_models.dart';
import 'package:y300/features/novel/domain/services/novel_sync_request_governor.dart';
import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';

/// 同一次同步内，长页超时后改用小页。章节来源页和同步断点仍按每页 200 条计算。
final class NovelAuthorPageLoader {
  NovelAuthorPageLoader({
    required this.gateway,
    required this.governor,
    required this.tid,
    required this.publisherId,
  });

  static const pageSize = 200;
  static const _smallPageSize = 20;
  static const _parts = pageSize ~/ _smallPageSize;

  final NovelThreadGateway gateway;
  final NovelSyncRequestGovernor governor;
  final String tid;
  final String publisherId;
  bool _useSmallPages = false;

  Future<ThreadDetailData> load(int page) async {
    if (!_useSmallPages) {
      try {
        return await _read(page, pageSize);
      } on TimeoutException {
        _useSmallPages = true;
      }
    }

    final firstPage = (page - 1) * _parts + 1;
    final posts = <ThreadPost>[];
    final pids = <String>{};
    late ThreadDetailData part;
    for (var index = 0; index < _parts; index++) {
      final requested = firstPage + index;
      part = await _read(requested, _smallPageSize);
      if (part.tid.trim() != tid ||
          part.currentPage != requested ||
          part.perPage != _smallPageSize ||
          part.posts.length > _smallPageSize ||
          part.posts.isEmpty ||
          part.posts.any((post) => !pids.add(post.pid.trim()))) {
        throw StateError('Inconsistent author page during timeout recovery');
      }
      posts.addAll(part.posts);
      if (!part.hasMore) break;
    }
    return ThreadDetailData(
      tid: tid,
      fid: part.fid,
      subject: part.subject,
      author: part.author,
      replies: part.replies,
      views: part.views,
      currentPage: page,
      perPage: pageSize,
      posts: posts,
      hasMoreOverride: part.hasMore,
    );
  }

  Future<ThreadDetailData> _read(int page, int size) => governor.schedule(
    () => gateway.loadAuthorPostsPage(
      tid: tid,
      authorId: publisherId,
      page: page,
      postsPerPage: size,
    ),
  );
}
