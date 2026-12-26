import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/board/categories/panel/category_color_option.dart';
import 'package:terminasks/ui/shared/radio/radio_row.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The eight colors of a category, as radio buttons of which one is chosen.
class CategoryColors extends StatelessWidget {
  /// Creates the colors of the category [name], with [value] marked.
  const CategoryColors({
    required this.name,
    required this.value,
    required this.onChanged,
    super.key,
  });

  static const double _gap = 5;

  /// The name of the category.
  final String name;

  /// The color that it has.
  final CategoryColor value;

  /// Hears the one that is chosen with the mouse or the arrows.
  final ValueChanged<CategoryColor> onChanged;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Cor de $name',
      child: RadioRow<CategoryColor>(
        values: CategoryColor.values,
        value: value,
        onChanged: onChanged,
        gaps: _gapsBefore(metrics),
        optionBuilder: (index, color, focus) => CategoryColorOption(
          color,
          key: ValueKey('color:$index'),
          focusNode: focus,
        ),
      ),
    );
  }

  /// The room before each color, so that each one starts on the whole pixel
  /// nearest to where the browser puts it.
  List<double> _gapsBefore(TerminalMetrics metrics) {
    const step = CategoryColorOption.side + _gap;
    final side = metrics.snap(CategoryColorOption.side);
    return [
      0,
      for (var index = 1; index < CategoryColor.values.length; index++)
        metrics.snap(index * step) - metrics.snap((index - 1) * step) - side,
    ];
  }
}
