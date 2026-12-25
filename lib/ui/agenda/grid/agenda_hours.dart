import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The names of the hours, each one in the middle of its line, all of them
/// brighter with the mouse on their column. The first one is not written.
///
/// The screen reader does not hear them. It takes the size that it is given.
class AgendaHours extends StatefulWidget {
  /// Creates the names from [firstHour] to the end of the day.
  const AgendaHours({
    required this.firstHour,
    required this.hourHeight,
    super.key,
  });

  /// The hour at the top, whose name is not written.
  final int firstHour;

  /// The pixels of each hour.
  final int hourHeight;

  @override
  State<AgendaHours> createState() => _AgendaHoursState();
}

class _AgendaHoursState extends State<AgendaHours> {
  static const double _right = 12;

  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final AgendaHours(:firstHour, :hourHeight) = widget;
    final half = metrics.snap(TerminalTypography.smallLine / 2);
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: ExcludeSemantics(
        child: AnimatedDefaultTextStyle(
          duration: motion.hover,
          curve: motion.soft,
          style: typography.small.copyWith(
            color: _isHovered ? colors.fg2 : colors.fg3,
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
      ),
    );
  }
}
