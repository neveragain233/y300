import 'package:flutter/material.dart';
import 'package:y300/features/thread/presentation/thread_detail_state.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_popup_menu.dart';
import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';

class ThreadDetailMoreMenu extends StatelessWidget {
  const ThreadDetailMoreMenu({
    super.key,
    required this.state,
    required this.onOnlyAuthor,
    required this.onAllPosts,
    required this.onReverseOrder,
    required this.onNormalOrder,
    this.onReturnHome,
    required this.onDisplaySettings,
    required this.onControlsSettings,
    required this.onBlockThread,
    this.onBlockAuthor,
  });

  final ThreadDetailPageState state;
  final VoidCallback onOnlyAuthor;
  final VoidCallback onAllPosts;
  final VoidCallback onReverseOrder;
  final VoidCallback onNormalOrder;
  final VoidCallback? onReturnHome;
  final VoidCallback onDisplaySettings;
  final VoidCallback onControlsSettings;
  final VoidCallback onBlockThread;
  final VoidCallback? onBlockAuthor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPopupMenuButton<String>(
      key: const Key('thread-detail-more-menu'),
      tooltip: l10n.threadDetailMore,
      itemBuilder: (context) => [
        if (state.supports(ThreadDetailCapability.alternateViews)) ...[
          AppPopupMenuItem<String>(
            value: state.isOnlyAuthorView ? 'all-posts' : 'only-author',
            label: state.isOnlyAuthorView
                ? l10n.threadDetailAllPosts
                : l10n.threadDetailOnlyAuthor,
            icon: const Icon(Icons.person_outline),
          ),
          AppPopupMenuItem<String>(
            value: state.isReverseOrderView ? 'normal-order' : 'reverse-order',
            label: state.isReverseOrderView
                ? l10n.threadDetailNormalOrder
                : l10n.threadDetailReverseOrder,
            icon: const Icon(Icons.swap_vert),
          ),
        ],
        AppPopupMenuItem<String>(
          value: 'controls-settings',
          label: l10n.threadControlsTitle,
          icon: const Icon(Icons.settings_suggest_outlined),
        ),
        AppPopupMenuItem<String>(
          key: const Key('thread-detail-display-settings-menu-item'),
          value: 'display-settings',
          label: l10n.threadDetailDisplaySettings,
          icon: const Icon(Icons.tune),
        ),
        AppPopupMenuItem<String>(
          key: const Key('thread-detail-block-menu-item'),
          value: 'block-thread',
          label: l10n.contentFilterBlockAction,
          icon: const Icon(Icons.visibility_off_outlined),
        ),
        if (onBlockAuthor != null)
          AppPopupMenuItem<String>(
            key: const Key('thread-detail-block-author-menu-item'),
            value: 'block-author',
            label: l10n.blacklistBlockAuthor,
            icon: const Icon(Icons.person_off_outlined),
            danger: true,
          ),
        if (onReturnHome != null)
          AppPopupMenuItem<String>(
            key: const Key('thread-detail-back-home-menu-item'),
            value: 'home',
            label: l10n.threadDetailBackHome,
            icon: const Icon(Icons.home_outlined),
          ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'only-author':
            onOnlyAuthor();
            return;
          case 'all-posts':
            onAllPosts();
            return;
          case 'reverse-order':
            onReverseOrder();
            return;
          case 'normal-order':
            onNormalOrder();
            return;
          case 'controls-settings':
            onControlsSettings();
            return;
          case 'display-settings':
            onDisplaySettings();
            return;
          case 'block-thread':
            onBlockThread();
            return;
          case 'block-author':
            onBlockAuthor?.call();
            return;
          case 'home':
            onReturnHome?.call();
            return;
        }
      },
    );
  }
}
