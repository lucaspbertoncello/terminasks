import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The hour beside the date, large, with its seconds small and faint.
class DayClock extends StatelessWidget {
  /// Creates the clock that shows [now].
  const DayClock({required this.now, super.key});

  /// The moment that is shown.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    // The seconds come down to stand on the row of the hour.
    final secondsDrop =
        typography.rowOf(typography.hour) - typography.rowOf(typography.body);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ClockTime(now.hour, now.minute).code,
          key: const ValueKey('time'),
          softWrap: false,
          style: typography.hour.copyWith(color: colors.fg),
        ),
        Padding(
          padding: EdgeInsets.only(top: metrics.snap(secondsDrop)),
          child: Text(
            ':${'${now.second}'.padLeft(2, '0')}',
            key: const ValueKey('seconds'),
            softWrap: false,
            style: typography.body.copyWith(color: colors.fg3),
          ),
        ),
      ],
    );
  }
}
