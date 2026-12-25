import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// A line of the list of categories. One of them is marked at a time, which the
/// arrows and the mouse change; the search keeps the focus.
class CategoryLine extends StatelessWidget {
  /// Creates the line around [children].
  const CategoryLine({
    required this.semanticLabel,
    required this.isMarked,
    required this.markedGround,
    required this.style,
    required this.onMark,
    required this.onPressed,
    required this.children,
    this.isChosen,
    super.key,
  });

  static const double _height = 30;
  static const double _side = 10;

  /// How high each line is.
  static double heightIn(TerminalMetrics metrics) => metrics.snap(_height);

  /// What stays above the letters of a line.
  static double insetIn(TerminalMetrics metrics) {
    return metrics.snap(
      (heightIn(metrics) - metrics.snap(TerminalTypography.smallLine)) / 2,
    );
  }

  /// What the screen reader says.
  final String semanticLabel;

  /// Whether it is the marked one.
  final bool isMarked;

  /// Its ground while it is marked.
  final Color markedGround;

  /// How its words are written.
  final TextStyle style;

  /// Hears the mouse that moves over it.
  final VoidCallback onMark;

  /// What a click does.
  final VoidCallback onPressed;

  /// Whether it is the category of the task; null when it is of none.
  final bool? isChosen;

  /// What is in it, from its top.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:metrics, :motion) = TerminalTheme.of(context);
    return MouseRegion(
      // Only a mouse that moves: a list that scrolls under it marks nothing.
      onHover: (_) => onMark(),
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        isToggled: isChosen,
        isFocusable: false,
        builder: (_, _) => AnimatedContainer(
          duration: motion.option,
          curve: motion.soft,
          height: heightIn(metrics),
          padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
          decoration: BoxDecoration(
            color: isMarked ? markedGround : null,
            borderRadius: BorderRadius.circular(TerminalCorners.control),
          ),
          child: AnimatedDefaultTextStyle(
            duration: motion.option,
            curve: motion.soft,
            style: style,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
