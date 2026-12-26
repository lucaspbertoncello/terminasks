import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// What is seen of a line of a list of options, which lights up under the mouse
/// or with the focus. What is written in [child] takes its ink.
class OptionLine extends StatelessWidget {
  /// Creates the line around [child].
  const OptionLine({
    required this.height,
    required this.isLit,
    required this.isChosen,
    required this.duration,
    required this.child,
    this.line = TerminalTypography.smallLine,
    this.end = _side,
    super.key,
  });

  static const double _side = 10;

  /// How high it is.
  final double height;

  /// Whether the mouse or the focus is on it.
  final bool isLit;

  /// Whether its option is chosen.
  final bool isChosen;

  /// How long it takes to light up, and to go out.
  final Duration duration;

  /// What is in it, [line] high.
  final Widget child;

  /// How high [child] is: a line of small text, or what is given.
  final double line;

  /// The room after [child].
  final double end;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final room = metrics.snap(height) - metrics.snap(line);
    return AnimatedContainer(
      duration: duration,
      curve: motion.soft,
      height: metrics.snap(height),
      padding: EdgeInsets.fromLTRB(
        metrics.snap(_side),
        metrics.snap(room / 2),
        metrics.snap(end),
        0,
      ),
      decoration: BoxDecoration(
        color: isLit ? colors.bg3 : null,
        borderRadius: BorderRadius.circular(TerminalCorners.control),
      ),
      child: AnimatedDefaultTextStyle(
        duration: duration,
        curve: motion.soft,
        style: typography.small.copyWith(
          color: isLit || isChosen ? colors.fg : colors.fg2,
        ),
        child: child,
      ),
    );
  }
}
