import 'package:flutter/material.dart';
import 'package:y300/l10n/app_localizations.dart';
import 'package:y300/shared/widgets/app_grouped_list.dart';

class ComposerAlignmentPanel extends StatelessWidget {
  const ComposerAlignmentPanel({
    super.key,
    required this.keyPrefix,
    required this.onSelected,
  });

  final String keyPrefix;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      key: Key('$keyPrefix-align-sheet'),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      children: [
        AppGroupedRow(
          key: Key('$keyPrefix-align-left'),
          leading: const Icon(Icons.format_align_left),
          title: AppLocalizations.of(context).composerAlignLeft,
          onTap: () => onSelected('left'),
        ),
        AppGroupedRow(
          key: Key('$keyPrefix-align-center'),
          leading: const Icon(Icons.format_align_center),
          title: AppLocalizations.of(context).composerAlignCenter,
          onTap: () => onSelected('center'),
        ),
        AppGroupedRow(
          key: Key('$keyPrefix-align-right'),
          leading: const Icon(Icons.format_align_right),
          title: AppLocalizations.of(context).composerAlignRight,
          onTap: () => onSelected('right'),
        ),
      ],
    );
  }
}
