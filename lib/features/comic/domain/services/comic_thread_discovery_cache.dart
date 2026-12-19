import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';

/// Per-refresh cache for narrow comic discovery documents.
final class ComicThreadDiscoveryCache {
  ComicThreadDiscoveryCache();

  final Map<String, ComicThreadDiscoveryDocument> _byTid =
      <String, ComicThreadDiscoveryDocument>{};

  final _failures = <String, DataReadFailureKind>{};

  DataReadFailureKind? failureFor(String tid) => _failures[tid];

  void recordFailure(String tid, DataReadFailureKind kind) {
    _failures[tid] = kind;
  }

  ComicThreadDiscoveryDocument? get(String tid) => _byTid[tid];

  void store(ComicThreadDiscoveryDocument document) {
    final tid = document.tid.trim();
    if (tid.isNotEmpty) {
      _failures.remove(tid);
      _byTid[tid] = document;
    }
  }

  bool contains(String tid) => _byTid.containsKey(tid);

  int get size => _byTid.length;
}
