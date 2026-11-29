import 'package:flutter/material.dart';
import 'package:y300/features/library_shared/domain/contracts/detail_module_adapter.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_popup_menu.dart';

/// 统一详情页的漫画渐进下载菜单项与动作执行。
abstract final class UnifiedDetailDownloadMenu {
  static List<PopupMenuEntry<String>> buildItems(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      AppPopupMenuItem<String>(
        key: const Key('unified-detail-download-next-five'),
        value: 'download-next-5',
        label: l10n.comicProgressiveDownloadNextFive,
        icon: const Icon(Icons.playlist_add_outlined),
      ),
      AppPopupMenuItem<String>(
        key: const Key('unified-detail-download-unread'),
        value: 'download-unread',
        label: l10n.comicProgressiveDownloadUnread,
        icon: const Icon(Icons.download_for_offline_outlined),
      ),
      AppPopupMenuItem<String>(
        key: const Key('unified-detail-download-all'),
        value: 'download-all',
        label: l10n.comicProgressiveDownloadAll,
        icon: const Icon(Icons.download_outlined),
      ),
    ];
  }

  static Future<int?> handleSelection({
    required String value,
    required String workId,
    required DetailChapterDownloadAdapter downloadAdapter,
    DetailProgressiveChapterDownloadAdapter? progressiveAdapter,
  }) async {
    if (value == 'download-next-5' && progressiveAdapter != null) {
      return progressiveAdapter.downloadNextUnread(workId: workId, count: 5);
    }
    if (value == 'download-unread') {
      if (progressiveAdapter != null) {
        return progressiveAdapter.downloadUnreadCount(workId: workId);
      }
      await downloadAdapter.downloadUnread(workId: workId);
      return null;
    }
    if (value == 'download-all') {
      if (progressiveAdapter != null) {
        return progressiveAdapter.downloadAllCount(workId: workId);
      }
      await downloadAdapter.downloadAll(workId: workId);
      return null;
    }
    return null;
  }
}
