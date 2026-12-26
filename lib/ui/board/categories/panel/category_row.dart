import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/board/categories/panel/category_colors.dart';
import 'package:terminasks/ui/board/categories/panel/category_name_field.dart';
import 'package:terminasks/ui/board/categories/panel/category_question.dart';
import 'package:terminasks/ui/board/categories/panel/category_row_focus.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/field_box/line_field_box.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The line of one category: its name, its colors and `excluir`, or the
/// question that `excluir` opens.
class CategoryRow extends StatelessWidget {
  /// Creates the line of [category].
  const CategoryRow({
    required this.category,
    required this.focus,
    required this.isUsed,
    required this.onRename,
    required this.onRecolor,
    required this.onAsk,
    required this.onDelete,
    required this.onKeep,
    super.key,
  });

  // Between the name, the colors and what deletes, in characters.
  static const double _gap = 1.6;

  /// The category.
  final Category category;

  /// Where the focus of the line goes.
  final CategoryRowFocus focus;

  /// Whether the question is about a category that tasks have; null while
  /// nothing is asked.
  final bool? isUsed;

  /// Gives the category another name; false when it was refused.
  final Future<bool> Function(String name) onRename;

  /// Hears the color that is chosen.
  final ValueChanged<CategoryColor> onRecolor;

  /// Hears `excluir`.
  final VoidCallback onAsk;

  /// Hears `excluir` of the question.
  final VoidCallback onDelete;

  /// Hears `manter`.
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final height = metrics.snap(LineFieldBox.panelHeight);
    final gap = SizedBox(width: metrics.snap(_gap * metrics.bodyCharacter));
    final isUsed = this.isUsed;
    return Focus(
      focusNode: focus.line,
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CategoryNameField(
                name: category.name,
                focusNode: focus.name,
                onRename: onRename,
              ),
            ),
            gap,
            if (isUsed == null) ...[
              WholeMiddle(
                child: CategoryColors(
                  name: category.name,
                  value: category.color,
                  onChanged: onRecolor,
                ),
              ),
              gap,
              WholeMiddle(
                child: TerminalButton(
                  key: const ValueKey('delete'),
                  label: 'excluir',
                  semanticLabel: 'Excluir ${category.name}',
                  kind: TerminalButtonKind.quiet,
                  focusNode: focus.delete,
                  onPressed: onAsk,
                ),
              ),
            ] else
              WholeMiddle(
                child: CategoryQuestion(
                  isUsed: isUsed,
                  keepFocus: focus.keep,
                  onDelete: onDelete,
                  onKeep: onKeep,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
