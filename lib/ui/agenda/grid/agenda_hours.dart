import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The names of the hours, each one in the middle of its line. The first one is
/// not written.
///
/// The screen reader does not hear them. It takes the size that it is given.
class AgendaHours extends StatelessWidget {
  /// Creates the names from [firstHour] to the end of the day.
  const AgendaHours({
    required this.firstHour,
    required this.hourHeight,
    required this.isLit,
    super.key,
  });

  static const double _right = 12;

  /// The hour at the top, whose name is not written.
  final int firstHour;

  /// The pixels of each hour.
  final int hourHeight;

  /// Whether all of them are brighter.
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final half = metrics.snap(TerminalTypography.smallLine / 2);
    return ExcludeSemantics(
      child: AnimatedDefaultTextStyle(
        duration: motion.hover,
        curve: motion.soft,
        style: typography.small.copyWith(
          color: isLit ? colors.fg2 : colors.fg3,
        ),
        child: Stack(
          children: [
            for (var at = 1; at < Duration.hoursPerDay - firstHour; at++)
              Positioned(
                right: metrics.snap(_right),
                top: metrics.snap((at * hourHeight).toDouble()) - half,
                child: WholeWidth(
                  key: ValueKey('hour:$at'),
                  child: Text(
                    ClockTime(firstHour + at, 0).code,
                    softWrap: false,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
