import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:y300/features/messages/application/message_channel_access_controller.dart';
import 'package:flutter/material.dart';
import 'package:y300/app/navigation/adaptive_detail_host.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_page_app_bar.dart';
import 'package:y300/shared/widgets/app_status_views.dart';

class MessageChannelClosedPage extends ConsumerWidget {
  const MessageChannelClosedPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppPageAppBar(
        leading: adaptiveDetailBackButton(context),
        title: l10n.profileMessageCenterTitle,
      ),
      body: ref.watch(messageChannelAccessProvider).isLoading
          ? AppLoadingState(label: l10n.commonLoading)
          : AppEmptyState(title: l10n.messageChannelClosed),
    );
  }
}
