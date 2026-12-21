import 'package:flutter/material.dart';
import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/features/cache/domain/models/image_cache_models.dart';
import 'package:y300/features/content_filter/presentation/widgets/thread_block_menu_button.dart';
import 'package:y300/features/forum/presentation/widgets/forum_display_theme.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/forum_cached_avatar.dart';
import 'package:y300/shared/widgets/forum_native_surface.dart';
import 'package:y300/shared/widgets/forum_thread_badges.dart';

/// 版块列表的单条主题卡片及其专用作者、页脚、标签、头像与计数组件。
class ForumDisplayThreadCard extends StatelessWidget {
  const ForumDisplayThreadCard({
    super.key,
    required this.thread,
    required this.titleColor,
    required this.onTap,
    required this.onTapTag,
    required this.palette,
  });

  final ForumThreadSummary thread;
  final Color titleColor;
  final VoidCallback onTap;
  final VoidCallback onTapTag;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final badges = thread.effectiveBadges;
    final eInk = EInkModeScope.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: ForumNativeSurfaceShadows.card(
          palette.stateLayer,
          eInk: eInk,
        ),
      ),
      child: Material(
        color: palette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('forum-thread-${thread.tid}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _Avatar(
                      url: thread.avatarUrl,
                      ownerId: thread.uid.trim().isNotEmpty
                          ? thread.uid
                          : thread.author,
                      threadId: thread.tid,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ThreadAuthorBlock(
                        thread: thread,
                        palette: palette,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ThreadBlockMenuButton(
                      tid: thread.tid,
                      subject: thread.subject,
                      authorId: thread.uid,
                      author: thread.author,
                      color: palette.bodyText,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  thread.subject,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: titleColor,
                    height: 1.28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  ForumThreadBadgeGroup(badges: badges),
                ],
                if (thread.excerpt.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    thread.excerpt.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: palette.bodyText, height: 1.35),
                  ),
                ],
                const SizedBox(height: 10),
                _ThreadFooter(
                  thread: thread,
                  onTapTag: onTapTag,
                  palette: palette,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThreadAuthorBlock extends StatelessWidget {
  const _ThreadAuthorBlock({required this.thread, required this.palette});

  final ForumThreadSummary thread;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final authorStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: palette.author,
      fontWeight: FontWeight.w700,
      height: 1.08,
    );
    final dateStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: palette.bodyText,
      fontWeight: FontWeight.w600,
      height: 1.08,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          thread.author.isNotEmpty
              ? thread.author
              : AppLocalizations.of(context).forumDisplayAnonymous,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: authorStyle,
        ),
        if (thread.dateline.trim().isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            thread.dateline.trim(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: dateStyle,
          ),
        ],
      ],
    );
  }
}

class _ThreadFooter extends StatelessWidget {
  const _ThreadFooter({
    required this.thread,
    required this.onTapTag,
    required this.palette,
  });

  final ForumThreadSummary thread;
  final VoidCallback onTapTag;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final tagName = _forumTagNameForDisplay(thread.sourceTagName);
    final hasTag = tagName != null;
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _MetricChip(
                icon: Icons.visibility_outlined,
                value: thread.views,
                palette: palette,
              ),
              _MetricChip(
                icon: Icons.chat_bubble_outline,
                value: thread.replies,
                palette: palette,
              ),
            ],
          ),
        ),
        if (hasTag) ...[
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              widthFactor: 1,
              child: _ThreadTagChip(
                thread: thread,
                tagName: tagName,
                onTapTag: onTapTag,
                palette: palette,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ThreadTagChip extends StatelessWidget {
  const _ThreadTagChip({
    required this.thread,
    required this.tagName,
    required this.onTapTag,
    required this.palette,
  });

  final ForumThreadSummary thread;
  final String tagName;
  final VoidCallback onTapTag;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final isClickable = thread.sourceTagUrl?.trim().isNotEmpty == true;
    final eInk = EInkModeScope.of(context);
    return InkWell(
      key: Key('forum-thread-tag-${thread.tid}'),
      borderRadius: BorderRadius.circular(8),
      onTap: isClickable ? onTapTag : null,
      // 点击高度独立于标签表面，保持原版的紧凑外观。
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: isClickable ? 48 : 25),
        child: Align(
          alignment: Alignment.centerRight,
          widthFactor: 1,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: eInk
                  ? palette.surfaceContainerLow
                  : palette.surfaceContainerHigh.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(8),
              border: !isClickable || eInk
                  ? Border.all(color: palette.outlineSoft)
                  : null,
              boxShadow: isClickable && !eInk
                  ? [
                      BoxShadow(
                        color: palette.stateLayer.withValues(alpha: 0.045),
                        blurRadius: 5,
                        offset: const Offset(0, 1.5),
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              child: Text(
                tagName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: palette.tag, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The hash is a forum-side visual marker, not part of the tag label shown
/// in the native list. Keep this normalization at the presentation boundary
/// so the raw tag value remains available for parsing, snapshots and routing.
String? _forumTagNameForDisplay(String? sourceTagName) {
  final normalized = sourceTagName?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  final displayName = normalized.replaceFirst(RegExp(r'^#+'), '').trim();
  return displayName.isEmpty ? null : displayName;
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.url,
    required this.ownerId,
    required this.threadId,
  });

  final String? url;
  final String ownerId;
  final String threadId;

  @override
  Widget build(BuildContext context) {
    return ForumCachedAvatar(
      key: Key('forum-thread-summary-avatar-$threadId'),
      imageUrl: url?.trim(),
      ownerId: ownerId,
      ownerType: ImageCacheOwnerType.forumDisplay,
      size: 36,
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.value,
    required this.palette,
  });

  final IconData icon;
  final int value;
  final ForumDisplayThemePalette palette;

  @override
  Widget build(BuildContext context) {
    final eInk = EInkModeScope.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: eInk
            ? palette.surfaceContainerLow
            : palette.surfaceContainerHigh.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(8),
        border: eInk ? Border.all(color: palette.outlineSoft) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: palette.bodyText),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              value.toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: palette.bodyText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
