import 'package:y300/shared/widgets/network_content_reveal.dart';
import 'package:flutter/material.dart';
import 'package:y300/app/navigation/main_shell_bottom_inset.dart';
import 'package:y300/shared/widgets/app_loading_indicator.dart';
import 'package:y300/features/messages/presentation/message_feed_controller.dart';
import 'package:y300/features/messages/presentation/widgets/message_feed_view.dart';
import 'package:y300/features/messages/presentation/widgets/message_read_status.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/services/localized_error_summary.dart';
import 'package:y300/shared/widgets/app_status_views.dart';
import 'package:y300/shared/widgets/delayed_loading_status.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';

/// Shared list chrome; private messages and notifications keep separate state.
class MessageFeedList<P, T> extends StatelessWidget {
  const MessageFeedList({
    super.key,
    required this.controller,
    required this.isActive,
    required this.listKey,
    required this.items,
    required this.itemBuilder,
    required this.loadingText,
    required this.emptyText,
    this.hiddenEmptyText,
    this.hiddenMoreHint,
  });
  final MessageFeedController<P> controller;
  final bool isActive;
  final PageStorageKey<String> listKey;
  final List<T> Function(P) items;
  final String? Function(P)? hiddenEmptyText;
  final String? hiddenMoreHint;
  final Widget Function(BuildContext, T) itemBuilder;
  final String loadingText;
  final String emptyText;

  @override
  Widget build(BuildContext context) => TickerMode(
    enabled: isActive,
    child: MessageFeedView<P>(
      controller: controller,
      isActive: isActive,
      builder: (context, state) {
        final data = state.data;
        final visible = data == null ? <T>[] : items(data);
        final hiddenTitle = data != null && visible.isEmpty
            ? hiddenEmptyText?.call(data)
            : null;
        final dockPadding = EdgeInsets.only(
          bottom: mainShellBottomScrollInset(context),
        );
        return AppRefreshIndicator(
          onRefresh: controller.refresh,
          child: EInkScrollPager(
            cornerPadding: EdgeInsets.only(
              right: 12,
              bottom: 16 + mainShellBottomScrollInset(context),
            ),
            edgeBottomInset: mainShellBottomScrollInset(context),
            child: NetworkContentReveal(
              identity: controller,
              isLoading: data == null && state.failure == null && isActive,
              hasContent: data != null,
              child: CustomScrollView(
                key: listKey,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (data == null)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: dockPadding,
                        child: state.failure != null
                            ? Center(
                                child: MessageReadStatus(
                                  failure: state.failure,
                                  onRetry: controller.refresh,
                                ),
                              )
                            : isActive
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  24,
                                  16,
                                  0,
                                ),
                                child: Align(
                                  alignment: Alignment.topCenter,
                                  child: DelayedLoadingStatus(
                                    label: loadingText,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    )
                  else if (visible.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: dockPadding,
                        child: AppEmptyState(
                          title: hiddenTitle ?? emptyText,
                          message: hiddenTitle != null && controller.hasMore
                              ? hiddenMoreHint
                              : null,
                          action: controller.hasMore || state.failure != null
                              ? KeyedSubtree(
                                  key: const Key('message-feed-footer'),
                                  child: _buildPageAction(context, state),
                                )
                              : null,
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                      sliver: SliverList.separated(
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) =>
                            itemBuilder(context, visible[index]),
                      ),
                    ),
                  if (data != null && visible.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        key: const Key('message-feed-footer'),
                        padding: const EdgeInsets.all(12),
                        child: controller.hasMore || state.failure != null
                            ? _buildPageAction(context, state)
                            : const SizedBox.shrink(),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: mainShellBottomScrollInset(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _buildPageAction(BuildContext context, MessageFeedState<P> state) {
    final l10n = AppLocalizations.of(context);
    final loadLabel = Text(l10n.messageLoadMore);
    final failure = state.failure;
    final retryRefresh = state.failedOperation == MessageFeedOperation.refresh;
    final Widget label;
    if (failure != null) {
      label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              LocalizedErrorSummary.resolve(l10n, failure),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(l10n.commonRetry),
        ],
      );
    } else if (isActive && state.operation == MessageFeedOperation.more) {
      label = DelayedLoadingStatus(
        key: const Key('message-feed-page-status'),
        label: l10n.messageLoadingMore,
        beforeDelay: loadLabel,
      );
    } else {
      label = loadLabel;
    }
    // The text button keeps the footer's control height across read and retry.
    return Center(
      child: TextButton(
        onPressed: state.isBusy
            ? null
            : retryRefresh
            ? controller.refresh
            : controller.loadMore,
        child: label,
      ),
    );
  }
}
