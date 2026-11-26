import 'package:flutter/material.dart';
import 'package:prism_ui/common_button.dart' as prism;
import 'package:y300/shared/widgets/app_prism_theme.dart';

class ComposerFontSizeButton extends StatelessWidget {
  const ComposerFontSizeButton({
    super.key,
    required this.size,
    required this.selected,
    required this.onPressed,
  });

  final int size;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Text(size.toString());
    const style = prism.ButtonStyle(
      minimumSize: Size.square(48),
      padding: EdgeInsets.symmetric(horizontal: 8),
    );
    return Semantics(
      selected: selected,
      child: AppPrismTheme(
        child: selected
            ? prism.FilledButton(
                style: style,
                onPressed: onPressed,
                child: text,
              )
            : prism.OutlinedButton(
                style: style,
                onPressed: onPressed,
                child: text,
              ),
      ),
    );
  }
}
