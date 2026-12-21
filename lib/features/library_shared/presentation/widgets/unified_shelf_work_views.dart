import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:y300/app/navigation/main_shell_bottom_inset.dart';
import 'package:y300/app/theme/app_layout_tokens.dart';
import 'package:y300/core/media/cover_focal_point.dart';
import 'package:y300/features/cache/presentation/widgets/library_cached_image.dart';
import 'package:y300/features/library_shared/domain/models/library_cover_asset.dart';
import 'package:y300/features/library_shared/domain/models/library_models.dart';
import 'package:y300/features/library_shared/presentation/services/library_shelf_text_resolver.dart';
import 'package:y300/features/library_shared/presentation/widgets/shelf_work_type_badge.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/eink_scroll_pager.dart';
import 'package:y300/shared/widgets/forum_media_loading_style.dart';
import 'package:y300/shared/widgets/library_cover_placeholder.dart';
import 'package:y300/shared/widgets/shelf/library_cover_identity.dart';
import 'package:y300/shared/widgets/shelf/shelf_cover_card.dart';
import 'package:y300/shared/widgets/shelf/shelf_cover_image.dart';
import 'package:y300/shared/widgets/shelf/shelf_grid_geometry.dart';
import 'package:y300/shared/widgets/shelf/shelf_theme_palette.dart';
import 'package:y300/shared/widgets/shelf/typographic_library_cover.dart';

/// 统一书架单个分类页的作品网格视图。
class UnifiedShelfWorkGrid extends StatefulWidget {
  const UnifiedShelfWorkGrid({
    super.key,
    required this.categoryId,
    required this.moduleKey,
    required this.items,
    required this.gridColumns,
    this.imageReferer,
    required this.useShelfCoverImage,
    required this.showUnreadBadge,
    required this.onTapItem,
    required this.onLongPressItem,
    required this.selectionEnabled,
    required this.selectedWorkIds,
  });

  final String categoryId;
  final LibraryModuleKey moduleKey;
  final List<LibraryWorkItem> items;
  final int gridColumns;
  final String? imageReferer;
  final bool useShelfCoverImage;
  final bool showUnreadBadge;
  final Future<void> Function(LibraryWorkItem item) onTapItem;
  final Future<void> Function(String workId) onLongPressItem;
  final bool selectionEnabled;
  final Set<String> selectedWorkIds;

  @override
  State<UnifiedShelfWorkGrid> createState() => _UnifiedShelfWorkGridState();
}

class _UnifiedShelfWorkGridState extends State<UnifiedShelfWorkGrid> {
  /// 每个分类页各自持有控制器，滚动位置不跨分类共享。
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ShelfGridGeometry.columnCount(
          constraints.maxWidth,
          widget.gridColumns,
        );
        final horizontalSpace =
            ShelfGridGeometry.contentPadding * 2 +
            ShelfGridGeometry.itemSpacing * (columns - 1);
        final itemWidth = (constraints.maxWidth - horizontalSpace) / columns;
        final rowExtent = itemWidth * 1.5 + ShelfGridGeometry.itemSpacing;
        return KeyedSubtree(
          key: PageStorageKey<String>(
            'unified-shelf-grid-storage-${widget.categoryId}',
          ),
          // 网格含横向手势，不启用边缘点击；角标避让右缘最近阅读按钮。
          child: EInkScrollPager(
            controller: _scrollController,
            edgeTapAllowed: false,
            cornerPadding: EdgeInsets.only(
              right: 12,
              bottom: 88 + mainShellBottomScrollInset(context),
            ),
            child: GridView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              controller: _scrollController,
              key: const Key('unified-shelf-grid-view'),
              // 保证短列表也能触发 RefreshIndicator 下拉手势。
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              // 大书架场景预渲染适度前后缓存，降低滑动抖动。
              scrollCacheExtent: ScrollCacheExtent.pixels(rowExtent),
              // 沉浸式主导航覆盖在正文上方时，末行仍能完整滚出底栏。
              padding: EdgeInsets.fromLTRB(
                ShelfGridGeometry.contentPadding,
                ShelfGridGeometry.contentPadding,
                ShelfGridGeometry.contentPadding,
                ShelfGridGeometry.contentPadding +
                    mainShellBottomScrollInset(context),
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: ShelfGridGeometry.itemSpacing,
                mainAxisSpacing: ShelfGridGeometry.itemSpacing,
                childAspectRatio: 2 / 3,
              ),
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final l10n = AppLocalizations.of(context);
                final source = item.source ?? widget.moduleKey;
                return ShelfCoverCard(
                  key: ValueKey<String>(
                    'unified-shelf-grid-item-${item.identityKey}',
                  ),
                  coverKey: item.identityKey,
                  identity: LibraryCoverIdentity.resolve(
                    moduleKey: source,
                    workId: item.workId,
                    coverAsset: item.coverAsset,
                  ),
                  title: LibraryShelfTextResolver.workTitle(
                    l10n,
                    source,
                    item.title,
                    item.workId,
                  ),
                  author: item.secondaryName,
                  coverImageUrl: item.coverImageUrl,
                  coverLocalPath: item.coverLocalPath,
                  customCoverLocalPath: item.customCoverLocalPath,
                  customCoverFocusX: item.customCoverFocusX,
                  customCoverFocusY: item.customCoverFocusY,
                  coverAsset: item.coverAsset,
                  imageReferer: widget.imageReferer,
                  coverLayerBuilder: widget.useShelfCoverImage
                      ? null
                      : _legacyCoverLayerBuilder,
                  onTap: () async => widget.onTapItem(item),
                  onLongPress: widget.selectionEnabled
                      ? () async => widget.onLongPressItem(item.identityKey)
                      : null,
                  topLeftBadge: widget.showUnreadBadge
                      ? _UnreadBadge(
                          count: item.unreadCount,
                          semanticLabel: l10n.libraryShelfUnreadBadgeSemantics(
                            item.unreadCount,
                          ),
                        )
                      : null,
                  trailingBadge: item.source == null
                      ? null
                      : ShelfWorkTypeBadge(
                          label: LibraryShelfTextResolver.workTypeBadge(
                            l10n,
                            item.source,
                          ),
                        ),
                  showTwoLineCustomEllipsis: true,
                  selected: widget.selectedWorkIds.contains(item.identityKey),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _legacyCoverLayerBuilder(
    BuildContext context,
    ShelfCoverLayerConfig config,
  ) {
    return LibraryCachedImage(
      localPath: config.localPath,
      imageUrl: config.remoteUrl,
      fit: config.fit,
      alignment: config.alignment,
      placeholder: config.placeholder,
      referer: config.imageReferer,
      fadeInDuration: ForumMediaLoadingStyle.fadeInDuration,
    );
  }
}

/// 统一书架单个分类页的作品列表视图。
class UnifiedShelfWorkList extends StatefulWidget {
  const UnifiedShelfWorkList({
    super.key,
    required this.categoryId,
    required this.moduleKey,
    required this.items,
    this.imageReferer,
    required this.useShelfCoverImage,
    required this.showUnreadBadge,
    required this.onTapItem,
    required this.onLongPressItem,
    required this.selectionEnabled,
    required this.selectedWorkIds,
  });

  final String categoryId;
  final LibraryModuleKey moduleKey;
  final List<LibraryWorkItem> items;
  final String? imageReferer;
  final bool useShelfCoverImage;
  final bool showUnreadBadge;
  final Future<void> Function(LibraryWorkItem item) onTapItem;
  final Future<void> Function(String workId) onLongPressItem;
  final bool selectionEnabled;
  final Set<String> selectedWorkIds;

  @override
  State<UnifiedShelfWorkList> createState() => _UnifiedShelfWorkListState();
}

class _UnifiedShelfWorkListState extends State<UnifiedShelfWorkList> {
  /// 每个分类页各自持有控制器，滚动位置不跨分类共享。
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: PageStorageKey<String>(
        'unified-shelf-list-storage-${widget.categoryId}',
      ),
      // 列表支持右划标记已读，不启用边缘点击；角标避让右缘最近阅读按钮。
      child: EInkScrollPager(
        controller: _scrollController,
        edgeTapAllowed: false,
        cornerPadding: EdgeInsets.only(
          right: 12,
          bottom: 88 + mainShellBottomScrollInset(context),
        ),
        child: ListView.separated(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          controller: _scrollController,
          key: const Key('unified-shelf-list-view'),
          // 保证短列表也能触发 RefreshIndicator 下拉手势。
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          // 大书架场景预渲染适度前后缓存，降低滑动抖动。
          scrollCacheExtent: const ScrollCacheExtent.pixels(82),
          padding: EdgeInsets.fromLTRB(
            0,
            8,
            0,
            8 + mainShellBottomScrollInset(context),
          ),
          itemCount: widget.items.length,
          separatorBuilder: (context, index) =>
              const Divider(height: 1, thickness: .5),
          itemBuilder: (context, index) {
            final item = widget.items[index];
            final selected = widget.selectedWorkIds.contains(item.identityKey);
            final shelfPalette = const ShelfThemePaletteResolver().resolve(
              Theme.of(context),
            );
            final leading = ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 52,
                height: 52,
                child: _buildLeadingCover(context, item, widget.moduleKey),
              ),
            );
            return AnimatedContainer(
              key: ValueKey<String>(
                'unified-shelf-list-item-${item.identityKey}',
              ),
              duration: AppLayoutTokens.motionDuration(context),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? shelfPalette.selectedBorder
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Material(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: ListTile(
                    key: ValueKey<String>(
                      'unified-shelf-list-tile-${item.identityKey}',
                    ),
                    minTileHeight: 72,
                    selected: selected,
                    onTap: () async => widget.onTapItem(item),
                    onLongPress: widget.selectionEnabled
                        ? () async => widget.onLongPressItem(item.identityKey)
                        : null,
                    leading: leading,
                    title: Text(
                      LibraryShelfTextResolver.workTitle(
                        AppLocalizations.of(context),
                        item.source ?? widget.moduleKey,
                        item.title,
                        item.workId,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: item.source == null && !widget.showUnreadBadge
                        ? null
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (item.source != null) ...[
                                ShelfWorkTypeBadge(
                                  label: LibraryShelfTextResolver.workTypeBadge(
                                    AppLocalizations.of(context),
                                    item.source,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              if (widget.showUnreadBadge)
                                _UnreadBadge(
                                  count: item.unreadCount,
                                  semanticLabel: AppLocalizations.of(context)
                                      .libraryShelfUnreadBadgeSemantics(
                                        item.unreadCount,
                                      ),
                                ),
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLeadingCover(
    BuildContext context,
    LibraryWorkItem item,
    LibraryModuleKey moduleKey,
  ) {
    final source = item.source ?? moduleKey;
    final hasCover = LibraryCoverSources.hasAny(
      asset: item.coverAsset,
      customLocalPath: item.customCoverLocalPath,
      customImageUrl: item.customCoverImageUrl,
      coverLocalPath: item.coverLocalPath,
      coverImageUrl: item.coverImageUrl,
    );
    if (!hasCover) {
      return TypographicLibraryCover(
        identity: LibraryCoverIdentity.resolve(
          moduleKey: source,
          workId: item.workId,
          coverAsset: item.coverAsset,
        ),
        title: LibraryShelfTextResolver.workTitle(
          AppLocalizations.of(context),
          source,
          item.title,
          item.workId,
        ),
        layout: LibraryCoverLayout.list,
      );
    }
    final shelfPalette = const ShelfThemePaletteResolver().resolve(
      Theme.of(context),
    );
    final placeholder = LibraryCoverPlaceholder(
      key: const Key('shelf-list-cover-placeholder'),
      color: shelfPalette.coverPlaceholderBackground,
    );
    // 焦点仅作用于自定义封面；展示来源封面时保持居中。
    final alignment = _isShowingCustomCover(item)
        ? coverAlignmentFromFocus(
            item.customCoverFocusX,
            item.customCoverFocusY,
          )
        : Alignment.center;
    if (!widget.useShelfCoverImage) {
      return LibraryCachedImage(
        localPath: _preferredLocalPath(item),
        imageUrl: _preferredRemoteUrl(item),
        fit: BoxFit.cover,
        alignment: alignment,
        placeholder: placeholder,
        referer: widget.imageReferer,
        fadeInDuration: ForumMediaLoadingStyle.fadeInDuration,
      );
    }
    return ShelfCoverImage(
      coverKey: item.workId,
      coverAsset: item.coverAsset,
      localPath: _preferredLocalPath(item),
      remoteUrl: _preferredRemoteUrl(item),
      imageReferer: widget.imageReferer,
      fit: BoxFit.cover,
      alignment: alignment,
      placeholder: placeholder,
      failureColor: shelfPalette.coverPlaceholderBackground,
      compactFailure: true,
    );
  }

  bool _isShowingCustomCover(LibraryWorkItem item) {
    if (item.coverAsset?.kind == LibraryCoverAssetKind.custom) {
      return true;
    }
    final custom = item.customCoverLocalPath?.trim();
    return custom != null && custom.isNotEmpty;
  }

  String? _preferredLocalPath(LibraryWorkItem item) {
    final custom = item.customCoverLocalPath?.trim();
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    final cover = item.coverLocalPath?.trim();
    return cover == null || cover.isEmpty ? null : cover;
  }

  String? _preferredRemoteUrl(LibraryWorkItem item) {
    final custom = item.customCoverImageUrl?.trim();
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    final cover = item.coverImageUrl?.trim();
    return cover == null || cover.isEmpty ? null : cover;
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count, required this.semanticLabel});

  final int count;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return const SizedBox.shrink();
    }
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$count',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
