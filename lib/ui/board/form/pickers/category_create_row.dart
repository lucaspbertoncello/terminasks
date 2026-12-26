import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/form/pickers/category_line.dart';
import 'package:terminasks/ui/shared/choice_list/create_row.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The line that creates a category with the name that was typed.
class CategoryCreateRow extends StatelessWidget {
  /// Creates the line of [name].
  const CategoryCreateRow(
    this.name, {
    required this.isMarked,
    required this.onMark,
    required this.onPressed,
    super.key,
  });

  static const double _gap = 8;

  /// The name of the category to create.
  final String name;

  /// Whether it is the marked one.
  final bool isMarked;

  /// Hears the mouse that moves over it.
  final VoidCallback onMark;

  /// What a click does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :typography) = TerminalTheme.of(
      context,
    );
    return CategoryLine(
      semanticLabel: 'criar "$name"',
      isMarked: isMarked,
      markedGround: tints.createGround,
      style: typography.small.copyWith(
        color: colors.accent,
        fontWeight: FontWeight.w600,
      ),
      onMark: onMark,
      onPressed: onPressed,
      children: [
        Expanded(
          child: CreateRow(
            gap: _gap,
            label: Text.rich(
              TextSpan(
                text: 'criar ',
                children: [
                  TextSpan(
                    text: '"$name"',
                    style: TextStyle(color: colors.fg),
                  ),
                ],
              ),
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
