import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/button/button_content.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The question that `excluir` of a category opens, with the answer that
/// deletes and the one that keeps.
class CategoryQuestion extends StatelessWidget {
  /// Creates the question.
  const CategoryQuestion({
    required this.isUsed,
    required this.keepFocus,
    required this.onDelete,
    required this.onKeep,
    super.key,
  });

  /// Whether tasks have the category.
  final bool isUsed;

  /// The focus of `manter`.
  final FocusNode keepFocus;

  /// Hears `excluir`.
  final VoidCallback onDelete;

  /// Hears `manter`.
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final gap = SizedBox(width: metrics.snap(metrics.bodyCharacter));
    // In the middle of a button, as the letters of its label.
    final above =
        metrics.insetIn(
          ButtonContent.defaultHeight,
          size: TerminalTypography.bodyLine,
        ) +
        metrics.hairline;
    return Row(
      key: const ValueKey('question'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: above),
          child: WholeWidth(
            child: Text(
              isUsed ? 'tem tarefas; ficam sem categoria.' : 'excluir?',
              softWrap: false,
              style: typography.body.copyWith(color: colors.fg2),
            ),
          ),
        ),
        gap,
        TerminalButton(
          key: const ValueKey('confirm'),
          label: 'excluir',
          kind: TerminalButtonKind.danger,
          onPressed: onDelete,
        ),
        gap,
        TerminalButton(
          key: const ValueKey('keep'),
          label: 'manter',
          focusNode: keepFocus,
          onPressed: onKeep,
        ),
      ],
    );
  }
}
