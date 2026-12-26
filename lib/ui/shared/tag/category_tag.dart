import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/ui/shared/tag/category_ink.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The tag of a category, as `+saúde`, on one line and in its color.
class CategoryTag extends StatelessWidget {
  /// Creates the tag of [category], written in [style].
  const CategoryTag(this.category, {required this.style, super.key});

  /// The category.
  final Category category;

  /// The size and the line of who shows it; the color is the category's.
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = TerminalTheme.of(context).colors;
    return WholeWidth(
      child: Text(
        categoryTag(category.name),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style.copyWith(color: categoryInk(category.color, colors)),
      ),
    );
  }
}
