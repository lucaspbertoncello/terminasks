import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/form/fields/picker_button.dart';
import 'package:terminasks/ui/shared/tag/category_ink.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The category of the task, as a button that shows its color and its name.
class CategoryField extends StatelessWidget {
  /// Creates the field of [category].
  const CategoryField({
    required this.category,
    required this.onPressed,
    super.key,
  });

  static const String _none = 'nenhuma';
  static const double _gap = 10;

  /// The category of the form; null when the task has none.
  final Category? category;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final category = this.category;
    return PickerButton(
      semanticLabel: 'Categoria: ${category?.name ?? _none}',
      onPressed: onPressed,
      child: Row(
        children: [
          _Swatch(category),
          SizedBox(width: metrics.snap(_gap)),
          Flexible(
            child: Text(
              key: const ValueKey('name'),
              category?.name.toLowerCase() ?? _none,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: typography.body.copyWith(
                color: category == null ? colors.fg3 : colors.fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The square of the color of [category], or a hollow one without it.
class _Swatch extends StatelessWidget {
  const _Swatch(this.category);

  static const double _side = 10;
  static const double _radius = 2.5;
  static const double _hollowBorder = 1.5;

  final Category? category;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final category = this.category;
    final side = metrics.snap(_side);
    // Centered by hand: half of what is left over may be half a pixel.
    final room = PickerButton.roomOf(metrics);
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
