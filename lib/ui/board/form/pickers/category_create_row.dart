import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/form/pickers/category_line.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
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
    final TerminalThemeData(:colors, :tints, :metrics, :typography) =
        TerminalTheme.of(context);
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
        const _Plus(),
        SizedBox(width: metrics.snap(_gap)),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: CategoryLine.insetIn(metrics)),
            child: Text.rich(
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

/// The `+` in its box, in the middle of the line.
class _Plus extends StatelessWidget {
  const _Plus();

  static const double _side = 16;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:tints, :metrics) = TerminalTheme.of(context);
    final height = CategoryLine.heightIn(metrics);
    final side = metrics.snap(_side);
    final above = metrics.snap((height - side) / 2);
    return Padding(
      padding: EdgeInsets.only(top: above, bottom: height - side - above),
      child: Container(
        key: const ValueKey('plus'),
        width: side,
        height: side,
        decoration: BoxDecoration(
          border: Border.all(
            color: tints.createBorder,
            width: metrics.hairline,
          ),
          borderRadius: BorderRadius.circular(TerminalCorners.control),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              // One pixel above the letters of the name, as today. The place
              // is counted from inside the border.
              top: CategoryLine.insetIn(metrics) - above - 2 * metrics.hairline,
              child: const Text(
                '+',
                softWrap: false,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
