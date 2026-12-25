import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_choices.dart';
import 'package:terminasks/ui/board/form/fields/category_swatch.dart';
import 'package:terminasks/ui/board/form/pickers/category_line.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The line of a category, or of `nenhuma`: its color, its name and whether it
/// is the one of the task.
class CategoryChoiceRow extends StatelessWidget {
  /// Creates the line of [category].
  const CategoryChoiceRow(
    this.category, {
    required this.isInUse,
    required this.isMarked,
    required this.onMark,
    required this.onPressed,
    super.key,
  });

  static const double _gap = 10;

  /// The category; null is `nenhuma`.
  final Category? category;

  /// Whether it is the one of the task.
  final bool isInUse;

  /// Whether it is the marked one.
  final bool isMarked;

  /// Hears the mouse that moves over it.
  final VoidCallback onMark;

  /// What a click does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final category = this.category;
    final gap = SizedBox(width: metrics.snap(_gap));
    final ink = category == null
        ? colors.fg3
        : isInUse || isMarked
        ? colors.fg
        : colors.fg2;
    return CategoryLine(
      semanticLabel: category?.name ?? noCategoryName,
      isChosen: isInUse,
      isMarked: isMarked,
      markedGround: colors.bg3,
      style: typography.small.copyWith(color: ink),
      onMark: onMark,
      onPressed: onPressed,
      children: [
        CategorySwatch(category, room: CategoryLine.heightIn(metrics)),
        gap,
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: _Word(
              category?.name.toLowerCase() ?? noCategoryName,
              boxKey: const ValueKey('name'),
              weight: isInUse ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
        if (isInUse) ...[
          gap,
          _Word('em uso', boxKey: const ValueKey('inUse'), ink: colors.fg3),
        ],
      ],
    );
  }
}

/// A word of the line, cut when it does not fit.
class _Word extends StatelessWidget {
  const _Word(
    this.text, {
    required this.boxKey,
    this.weight = FontWeight.w400,
    this.ink,
  });

  final String text;

  /// The key of its box, which is as high as a line of the body.
  final Key boxKey;
  final FontWeight weight;

  /// Without it, the ink of the line.
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final height = metrics.snap(TerminalTypography.bodyLine);
    final above = metrics.snap((CategoryLine.heightIn(metrics) - height) / 2);
    return Padding(
      padding: EdgeInsets.only(top: above),
      child: SizedBox(
        key: boxKey,
        height: height,
        child: Padding(
          padding: EdgeInsets.only(top: CategoryLine.insetIn(metrics) - above),
          child: WholeWidth(
            child: Text(
              text,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: ink, fontWeight: weight),
            ),
          ),
        ),
      ),
    );
  }
}
