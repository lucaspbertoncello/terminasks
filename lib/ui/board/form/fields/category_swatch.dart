import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/shared/tag/category_ink.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The square of the color of a category, or a hollow one without it, in the
/// middle of a line.
class CategorySwatch extends StatelessWidget {
  /// Creates the square of [category] in a line that is [room] high.
  const CategorySwatch(this.category, {required this.room, super.key});

  static const double _side = 10;
  static const double _radius = 2.5;
  static const double _hollowBorder = 1.5;

  /// The category; null draws the hollow one.
  final Category? category;

  /// How high the line is, in whole pixels.
  final double room;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final category = this.category;
    final side = metrics.snap(_side);
    // Centered by hand: half of what is left over may be half a pixel.
    final above = metrics.snap((room - side) / 2);
    return Padding(
      padding: EdgeInsets.only(top: above, bottom: room - side - above),
      child: SizedBox.square(
        key: const ValueKey('swatch'),
        dimension: side,
        child: Container(
          decoration: BoxDecoration(
            color: category == null
                ? null
                : categoryInk(category.color, colors),
            // Today's app draws it with an inset shadow, which keeps its
            // 1.5 px where a border would be cut to whole pixels.
            border: category == null
                ? Border.all(color: colors.line2, width: _hollowBorder)
                : null,
            borderRadius: BorderRadius.circular(_radius),
          ),
        ),
      ),
    );
  }
}
