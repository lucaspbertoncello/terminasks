import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The line of now across a day, with a ball where it starts. It is a child of
/// the stack of that day, and takes no press.
class NowLine extends StatelessWidget {
  /// Creates the line at [top], on a whole pixel, from the inside of the line
  /// that is on the left of the day.
  const NowLine({required this.top, super.key});

  static const double _thickness = 1.5;
  static const double _ball = 6;

  /// Where the line starts, from the top of the day.
  final double top;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final ball = metrics.snap(_ball);
    final half = metrics.snap(_ball / 2);
    return Positioned(
      left: metrics.hairline - half,
      right: 0,
      top: top - half,
      height: ball,
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              left: half,
              right: 0,
              top: half,
              height: metrics.stroke(_thickness),
              child: ColoredBox(color: colors.accent),
            ),
            Positioned(
              left: 0,
              top: 0,
              width: ball,
              height: ball,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
