import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The hour beside the date, large, with its seconds small and faint.
class DayClock extends StatelessWidget {
  /// Creates the clock that shows [now].
  const DayClock({required this.now, super.key});

  static const double _timeSize = 22;
  static const double _timeLine = 28;
  static const double _timeSpacing = -0.22;

  // How far the seconds come down to stand on the line of the hour, as today's
  // app places them.
  static const double _secondsDrop = 5;

  /// The moment that is shown.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ClockTime(now.hour, now.minute).code,
          key: const ValueKey('time'),
          softWrap: false,
          style: typography.title.copyWith(
            fontSize: _timeSize,
            height: _timeLine / _timeSize,
            letterSpacing: _timeSpacing,
            color: colors.fg,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: metrics.snap(_secondsDrop)),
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
