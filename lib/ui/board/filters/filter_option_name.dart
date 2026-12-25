import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/filter_options.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/shared/tag/category_ink.dart';
import 'package:terminasks/ui/shared/tag/priority_tag.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The name of an option in its color: a category in its own, a priority as
/// on a card, and the other ones in the color of their line.
class FilterOptionName extends StatelessWidget {
  /// Creates the name of [option], of [facet].
  const FilterOptionName({
    required this.facet,
    required this.option,
    required this.categories,
    super.key,
  });

  /// What the option is of.
  final FilterFacet facet;

  /// The option that is named.
  final FilterOption option;

  /// The categories there are.
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    if (facet == FilterFacet.priority) {
      final priority = TaskPriority.values.firstWhere(
        (priority) => '${priority.level}' == option.code,
      );
      // Unlike a card, today's list has no color for the low one.
      if (priority != TaskPriority.low) {
        return PriorityTag(priority, isDone: false);
      }
    }
    final colors = TerminalTheme.of(context).colors;
    final category = facet == FilterFacet.category
        ? categories.where((one) => one.id == option.code).firstOrNull
        : null;
    return WholeWidth(
      child: Text(
        option.name,
        softWrap: false,
        style: category == null
            ? null
            : TextStyle(color: categoryInk(category.color, colors)),
      ),
    );
  }
}
