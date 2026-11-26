import 'package:flutter/material.dart';
import 'package:y300/app/theme/app_theme_semantics.dart';
import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/native_page_dropdown_button.dart';

/// Shared page navigation for native lists and detail surfaces.
class NativePaginationBar extends StatelessWidget {
  const NativePaginationBar({
    super.key,
    required this.currentPage,
    required this.lastPage,
    required this.hasMore,
    required this.canLoadPrevious,
    required this.isLoading,
    required this.onLoadPrevious,
    required this.onLoadNext,
    required this.onSelectPage,
    required this.previousLabel,
    required this.currentLabel,
    required this.nextLabel,
    required this.previousButtonKey,
    required this.currentPageButtonKey,
    required this.nextButtonKey,
    required this.menuKeyPrefix,
    this.padding = EdgeInsets.zero,
    this.spacing = 8,
    this.loadingNextChild,
    this.canLoadNext,
  });

  final int currentPage;
  final int? lastPage;
  final bool hasMore;
  final bool canLoadPrevious;
  final bool isLoading;
  final VoidCallback onLoadPrevious;
  final VoidCallback onLoadNext;
  final ValueChanged<int> onSelectPage;
  final String previousLabel;
  final String currentLabel;
  final String nextLabel;
  final Key previousButtonKey;
  final Key currentPageButtonKey;
  final Key nextButtonKey;
  final String menuKeyPrefix;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final Widget? loadingNextChild;
  final bool? canLoadNext;

  @override
  Widget build(BuildContext context) {
    final buttonStyle = _pageButtonStyle(Theme.of(context));
    return Padding(
      padding: padding,
      child: Center(
        heightFactor: 1,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: spacing,
          runSpacing: spacing,
          children: [
            NativePaginationButton(
              key: previousButtonKey,
              label: previousLabel,
              onPressed: canLoadPrevious && !isLoading ? onLoadPrevious : null,
            ),
            NativePageDropdownButton(
              buttonKey: currentPageButtonKey,
              menuKeyPrefix: menuKeyPrefix,
              currentPage: currentPage,
              lastPage: lastPage,
              hasMore: hasMore,
              enabled: !isLoading,
              label: currentLabel,
              style: buttonStyle,
              onSelected: onSelectPage,
            ),
            if (isLoading && loadingNextChild == null)
              AppMotion.reduceMotion(context)
                  ? SizedBox(
                      height: 34,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              AppLocalizations.of(context)
                                  .threadDetailPageLoading,
                              key: const Key('native-pagination-loading-text'),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox(
                      width: 72,
                      height: 34,
                      child: Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
            else
              NativePaginationButton(
                key: nextButtonKey,
                label: nextLabel,
                onPressed: !isLoading && (canLoadNext ?? hasMore)
                    ? onLoadNext
                    : null,
                child: isLoading ? loadingNextChild! : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// Filled page-navigation button shared by forum lists and thread pagination.
///
/// Keeping the geometry and colors here means a surface that reuses the button
/// renders the same enabled, disabled and pressed states as the forum list.
class NativePaginationButton extends StatelessWidget {
  /// Creates a page-navigation button with [label] or an explicit [child].
  const NativePaginationButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.child,
  });

  /// Visible label text when [child] is null.
  final String label;

  /// Optional replacement label widget (for delayed loading states).
  final Widget? child;

  /// Action for an enabled button; null renders the disabled state.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: TextButton(
        onPressed: onPressed,
        style: _pageButtonStyle(Theme.of(context)),
        child: child ?? Text(label),
      ),
    );
  }
}

// Keep the forum list's palette here so every pagination surface resolves the
// same enabled, disabled and background colors for the active theme.
ButtonStyle _pageButtonStyle(ThemeData theme) {
  final scheme = theme.colorScheme;
  final native = theme.y300NativeContent;
  final isDark = theme.brightness == Brightness.dark;
  final eInk = scheme.shadow == Colors.transparent;
  final background = eInk
      ? scheme.surface
      : (isDark
                ? scheme.surfaceContainerHighest
                : Color.lerp(scheme.secondaryContainer, native.card, 0.58)!)
            .withValues(alpha: 0.42);
  return TextButton.styleFrom(
    backgroundColor: background,
    disabledBackgroundColor: background,
    foregroundColor: eInk
        ? scheme.onSurface
        : (isDark ? scheme.primary : native.accent),
    disabledForegroundColor: isDark
        ? scheme.onSurfaceVariant.withValues(alpha: 0.44)
        : native.disabled,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    side: eInk
        ? BorderSide(
            color: scheme.brightness == Brightness.dark
                ? const Color(0xFFB0B0B0)
                : const Color(0xFF2E2E2E),
          )
        : null,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    textStyle: theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w700,
    ),
  );
}
