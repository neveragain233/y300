part of 'thread_detail_widgets.dart';

/// Shared title geometry for entry states before a post list is available.
class ThreadDetailEntrySurface extends StatelessWidget {
  const ThreadDetailEntrySurface({
    super.key,
    required this.subject,
    required this.child,
  });

  final String subject;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = ThreadDetailNativePalette.resolve(Theme.of(context));
    return SingleChildScrollView(
      // Loading/error scrolling must not restore or alter the post position.
      primary: false,
      padding: const EdgeInsets.fromLTRB(
        ForumContentSpacing.readableBodyHorizontal,
        ForumContentSpacing.listTop + ForumContentSpacing.postCardHeaderTop,
        ForumContentSpacing.readableBodyHorizontal,
        ForumContentSpacing.listBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (subject.trim().isNotEmpty) ...[
            _FirstPostThreadSummary(subject: subject, palette: palette),
            const SizedBox(height: 11),
          ],
          child,
        ],
      ),
    );
  }
}

/// Shared error surface for thread detail before any post list is loaded.
class ThreadDetailErrorView extends StatelessWidget {
  const ThreadDetailErrorView({
    super.key,
    required this.subject,
    required this.message,
    required this.onRetry,
    this.onOpenHome,
  });

  final String subject;
  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onOpenHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ThreadDetailEntrySurface(
      subject: subject,
      child: AppErrorState(
        message: message,
        retryLabel: l10n.commonRetry,
        retryKey: const Key('thread-detail-retry-button'),
        onRetry: onRetry,
        secondaryAction: onOpenHome == null
            ? null
            : TextButton(
                onPressed: onOpenHome,
                child: Text(l10n.threadPostOpenHome),
              ),
      ),
    );
  }
}
