part of 'thread_detail_page.dart';

extension _ThreadDetailFilterHelpers on _ThreadDetailPageState {
  BlockedThread? _blockedRuleFor(List<BlockedThread>? rules) {
    if (rules == null) {
      return null;
    }
    final target = ThreadBlockIdentity.normalizeTid(widget.tid);
    if (target == null) {
      return null;
    }
    for (final rule in rules) {
      if (rule.tid == target) {
        return rule;
      }
    }
    return null;
  }

  /// 与渲染条目共用同一份展示顺序：未展开折叠栏时不包含尾部被屏蔽回复，
  /// 使翻楼导航跳过未展开区；展开后再并入序列。
  List<ThreadPost> _displayPostsFor(ThreadDetailPageState state) {
    final moved = _replyTail.movedPids;
    final posts = <ThreadPost>[
      for (final post in state.posts)
        if (!moved.contains(post.pid)) post,
    ];
    if (!_replyTail.showTail || !_filteredTailExpanded) return posts;
    final seen = <String>{for (final post in posts) post.pid};
    for (final post in _replyTail.tailPosts) {
      if (seen.add(post.pid)) posts.add(post);
    }
    return posts;
  }

  ThreadReplyFilterReason _evaluateReplyFilter(
    ThreadPost post, {
    required Set<String> blacklistedUserIds,
    required KeywordFilterRuleSet keywordRules,
    String? convertedHtml,
  }) {
    if (post.isFirst || post.number == 1) return ThreadReplyFilterReason.none;
    final authorId = post.authorId.trim();
    final isBlacklisted =
        authorId.isNotEmpty && blacklistedUserIds.contains(authorId);
    final matchedDetail = keywordRules.hasReplyRules
        ? KeywordFilterMatcher.matchReplyHtmlDetail(
            post.message,
            keywordRules.replyRules,
            excludeQuotes: true,
            convertedHtml: convertedHtml,
            allowRules: keywordRules.activeAllowRules,
            authorId: authorId,
            whitelistedUserIds: keywordRules.whitelistedUserIds,
          )
        : null;
    return !isBlacklisted && matchedDetail == null
        ? ThreadReplyFilterReason.none
        : ThreadReplyFilterReason(
            isBlacklistedAuthor: isBlacklisted,
            matchedKeyword: matchedDetail?.rule.keyword,
            matchedSnippet: matchedDetail?.snippet,
          );
  }

  String? _topicPidOf(List<ThreadPost> posts) =>
      posts.where((p) => p.isFirst || p.number == 1).firstOrNull?.pid;

  String _queryIdentityFor(ThreadDetailPageState state) {
    final entries = state.queryParameters.entries.toList()
      ..sort((left, right) => left.key.compareTo(right.key));
    return Uri(queryParameters: Map.fromEntries(entries)).query;
  }

  Set<String> _tailMembershipFor(
    Set<String> blacklistedUserIds, {
    required String? allowedAuthorId,
  }) {
    if (blacklistedUserIds.isEmpty) return const <String>{};
    final allowed = allowedAuthorId?.trim();
    return Set<String>.unmodifiable(
      allowed == null || allowed.isEmpty
          ? blacklistedUserIds
          : blacklistedUserIds.where((id) => id != allowed),
    );
  }
}
