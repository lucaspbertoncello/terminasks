import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// One day in the grid of a month: its number and, when it has one, its dot.
class MonthDayCell extends StatelessWidget {
  /// Creates the cell of [day].
  const MonthDayCell(
    this.day, {
    required this.isChosen,
    required this.isToday,
    required this.semanticLabel,
    required this.dot,
    required this.focusNode,
    required this.onPressed,
    super.key,
  });

  static const double _height = 30;

  /// The day.
  final Day day;

  /// Whether it is the chosen one, which looks the same when it is also today.
  final bool isChosen;

  /// Whether it is today.
  final bool isToday;

  /// What the screen reader says of it.
  final String semanticLabel;

  /// The color of its dot; null when it has none.
  final Color? dot;

  /// The focus of the cell, when somebody else needs to give it.
  final FocusNode? focusNode;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      isToggled: isChosen,
      focusNode: focusNode,
      builder: (_, states) =>
          _Face(this, isHovered: states.contains(WidgetState.hovered)),
    );
  }
}

/// What is seen of a [MonthDayCell].
class _Face extends StatelessWidget {
  const _Face(this.cell, {required this.isHovered});

  final MonthDayCell cell;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final (ink, weight) = switch (cell) {
      MonthDayCell(isChosen: true) => (colors.onAccent, FontWeight.w600),
      MonthDayCell(isToday: true) => (colors.green, FontWeight.w700),
      _ => (isHovered ? colors.fg : colors.fg2, FontWeight.w400),
    };
    return AnimatedContainer(
      duration: motion.hover,
      curve: motion.soft,
      height: metrics.snap(MonthDayCell._height),
      decoration: BoxDecoration(
        color: cell.isChosen
            ? colors.accent
            : isHovered
            ? colors.bg3
            : null,
        borderRadius: BorderRadius.circular(TerminalCorners.block),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AnimatedDefaultTextStyle(
              duration: motion.hover,
              curve: motion.soft,
              style: typography.body.copyWith(color: ink),
              child: Text(
                '${cell.day.dayOfMonth}',
                softWrap: false,
                // Here, so that only the color goes little by little.
                style: TextStyle(fontWeight: weight),
              ),
            ),
          ),
          if (cell.dot case final color?) _Dot(color),
        ],
      ),
    );
  }
}

/// The dot at the foot of a cell.
class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomSingleChildLayout(
      delegate: _DotPlace(TerminalTheme.of(context).metrics),
      child: DecoratedBox(
        key: const ValueKey('dot'),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// Puts the dot in the middle of the foot of its cell, on whole pixels.
class _DotPlace extends SingleChildLayoutDelegate {
  const _DotPlace(this._metrics);

  static const double _side = 4;
  static const double _bottom = 3;

  final TerminalMetrics _metrics;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints.tight(Size.square(_metrics.snap(_side)));
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return Offset(
      _metrics.snap((size.width - childSize.width) / 2),
      size.height - _metrics.snap(_bottom) - childSize.height,
    );
  }

  @override
  bool shouldRelayout(_DotPlace oldDelegate) {
    return _metrics != oldDelegate._metrics;
  }
}
