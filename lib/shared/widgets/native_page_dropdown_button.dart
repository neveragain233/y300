import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prism_ui/dialog.dart' as prism_dialog;
import 'package:prism_ui/popup.dart' as prism;
import 'package:prism_ui/theme_data.dart' as prism_theme;
import 'package:y300/core/eink/eink_mode_scope.dart';
import 'package:y300/core/motion/app_motion.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_confirm_dialog.dart';
import 'package:y300/shared/widgets/app_loading_indicator.dart';
import 'package:y300/shared/widgets/app_prism_theme.dart';
import 'package:y300/shared/widgets/app_text_input.dart';

/// A lazy, anchored page picker for native forum pagination surfaces.
///
/// Uses prism_ui's [prism.PopupAnchor] + [prism.PopupMenu.builder] pushed onto
/// the root navigator so only visible rows are built even for large page
/// counts while the menu stays above the immersive bottom dock.
class NativePageDropdownButton extends StatefulWidget {
  const NativePageDropdownButton({
    super.key,
    required this.buttonKey,
    required this.menuKeyPrefix,
    required this.currentPage,
    required this.lastPage,
    required this.hasMore,
    required this.enabled,
    required this.label,
    required this.style,
    required this.onSelected,
    this.isLoading = false,
  });

  final Key buttonKey;
  final String menuKeyPrefix;
  final int currentPage;
  final int? lastPage;
  final bool hasMore;
  final bool enabled;
  final String label;
  final ButtonStyle? style;
  final ValueChanged<int> onSelected;
  final bool isLoading;

  @override
  State<NativePageDropdownButton> createState() =>
      _NativePageDropdownButtonState();
}

class _NativePageDropdownButtonState extends State<NativePageDropdownButton> {
  static const int _maxVisibleItems = 7;

  int get _currentPage => math.max(1, widget.currentPage);

  int? get _knownLastPage {
    final last = widget.lastPage;
    return last != null && last > 0 ? last : null;
  }

  int get _pageCount {
    final knownLastPage = _knownLastPage;
    return knownLastPage != null
        ? math.max(_currentPage, knownLastPage)
        : _currentPage + (widget.hasMore ? 1 : 0);
  }

  void _selectIfCurrent(int target) {
    if (!mounted ||
        !widget.enabled ||
        widget.isLoading ||
        target < 1 ||
        target > _pageCount ||
        target == _currentPage) {
      return;
    }
    widget.onSelected(target);
  }

  Future<void> _openJumpPageDialog() async {
    if (!mounted || !widget.enabled || widget.isLoading) {
      return;
    }
    final latestPageCount = _pageCount;
    if (latestPageCount <= 1) {
      return;
    }
    final eInk =
        EInkModeScope.of(context) ||
        Theme.of(context).colorScheme.scrim == Colors.transparent;
    final jumped = await prism_dialog.showFloatingDialog<int>(
      context: context,
      barrierColor: eInk ? Colors.transparent : null,
      child: _JumpPageDialog(
        menuKeyPrefix: widget.menuKeyPrefix,
        currentPage: _currentPage,
        pageCount: latestPageCount,
      ),
    );
    if (jumped == null) {
      return;
    }
    _selectIfCurrent(jumped);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentPage = _currentPage;
    final knownLastPage = _knownLastPage;
    final pageCount = _pageCount;
    final hasMultiplePages = pageCount > 1;
    final canOpenMenu = widget.enabled && !widget.isLoading && hasMultiplePages;
    final showJumpAction = pageCount > _maxVisibleItems;
    final reduceMotion = AppMotion.reduceMotion(context);
    final semanticsLabel = knownLastPage != null && knownLastPage > 1
        ? l10n.commonPageOf(currentPage, knownLastPage)
        : widget.label;
    final theme = prism_theme.ThemeData(
      colorScheme: prismColorSchemeOf(Theme.of(context).colorScheme),
    );

    return Semantics(
      label: semanticsLabel,
      value: widget.isLoading ? l10n.threadDetailPageLoading : null,
      liveRegion: widget.isLoading,
      child: prism.PopupAnchor(
        useRootNavigator: true,
        placement: prism.PopupPlacement.overAnchorCenter,
        bare: true,
        runsPickedAfterReturn: false,
        reduceMotion: reduceMotion,
        theme: theme,
        targetBuilder: (open) => SizedBox(
          key: widget.buttonKey,
          height: 34,
          child: TextButton(
            onPressed: canOpenMenu ? open : null,
            style: widget.style,
            child: Builder(
              builder: (buttonContext) {
                final textStyle = DefaultTextStyle.of(buttonContext).style;
                return ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(widget.label),
                      if (knownLastPage != null && knownLastPage > 1)
                        Text(
                          ' / $knownLastPage',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: textStyle.color?.withValues(alpha: 0.72),
                          ),
                        ),
                      if (widget.isLoading) ...[
                        const SizedBox(width: 6),
                        if (reduceMotion)
                          Text(
                            l10n.threadDetailPageLoading,
                            key: const Key('native-pagination-loading-text'),
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: textStyle.color?.withValues(alpha: 0.72),
                            ),
                          )
                        else
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: AppProgressSpinner(strokeWidth: 1.8),
                          ),
                      ] else if (hasMultiplePages) ...[
                        const SizedBox(width: 2),
                        const Icon(Icons.arrow_drop_down, size: 16),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        popupBuilder: (_) => prism.PopupMenu.builder(
          key: Key('${widget.menuKeyPrefix}-page-menu'),
          listKey: Key('${widget.menuKeyPrefix}-page-list'),
          itemCount: pageCount,
          checkedIndex: currentPage - 1,
          maxVisibleItems: _maxVisibleItems,
          minWidth: 132,
          widthSampleLabels: <String>['$pageCount'],
          headerItem: showJumpAction
              ? prism.PopupMenuItem(
                  key: Key('${widget.menuKeyPrefix}-jump-page-action'),
                  label: l10n.commonJumpToPage,
                  leading: const Icon(Icons.tag, size: 15),
                  onPressed: _openJumpPageDialog,
                )
              : null,
          itemBuilder: (index) {
            final page = index + 1;
            final selected = page == currentPage;
            return prism.PopupMenuItem(
              key: Key('${widget.menuKeyPrefix}-page-option-$page'),
              label: '$page',
              checked: selected,
              onPressed: () => _selectIfCurrent(page),
            );
          },
        ),
      ),
    );
  }
}

class _JumpPageDialog extends StatefulWidget {
  const _JumpPageDialog({
    required this.menuKeyPrefix,
    required this.currentPage,
    required this.pageCount,
  });

  final String menuKeyPrefix;
  final int currentPage;
  final int pageCount;

  @override
  State<_JumpPageDialog> createState() => _JumpPageDialogState();
}

class _JumpPageDialogState extends State<_JumpPageDialog> {
  late final TextEditingController _controller = () {
    final initial = '${widget.currentPage}';
    return TextEditingController.fromValue(
      TextEditingValue(
        text: initial,
        selection: TextSelection(baseOffset: 0, extentOffset: initial.length),
      ),
    );
  }();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 1 || parsed > widget.pageCount) {
      setState(() {
        _errorText = l10n.commonJumpToPageInvalid(widget.pageCount);
      });
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppFormDialog(
      key: Key('${widget.menuKeyPrefix}-jump-page-dialog'),
      title: l10n.commonJumpToPage,
      hasFields: true,
      content: AppTextInput(
        key: Key('${widget.menuKeyPrefix}-jump-page-input'),
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.go,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        hintText: l10n.commonJumpToPageHint(widget.pageCount),
        errorText: _errorText,
        onChanged: (_) {
          if (_errorText != null) {
            setState(() => _errorText = null);
          }
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        AppDialogAction(
          label: l10n.commonCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppDialogAction(
          key: Key('${widget.menuKeyPrefix}-jump-page-confirm'),
          label: l10n.commonConfirm,
          onPressed: _submit,
        ),
      ],
    );
  }
}
