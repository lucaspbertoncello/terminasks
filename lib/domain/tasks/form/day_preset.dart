import 'package:terminasks/domain/calendar/clock_time.dart';

/// What the screen calls the day with no set hour, wherever it says it.
const String anyTimeLabel = 'qualquer momento';

/// A ready-made stretch of the day that the form offers.
enum DayPreset {
  /// The day with no set hour.
  any(anyTimeLabel, (8, 0), (23, 59)),

  /// The working hours.
  office('expediente', (9, 0), (17, 0)),

  /// The morning.
  morning('manhã', (8, 0), (12, 0)),

  /// The afternoon.
  afternoon('tarde', (13, 0), (18, 0)),

  /// The evening.
  evening('noite', (18, 0), (22, 0));

  const DayPreset(this.label, this._from, this._to);

  /// The name of this stretch on screen.
  final String label;

  // Hour and minute: a ClockTime cannot be a constant.
  final (int, int) _from;
  final (int, int) _to;

  /// When it starts.
  ClockTime get start => ClockTime(_from.$1, _from.$2);

  /// When it ends.
  ClockTime get end => ClockTime(_to.$1, _to.$2);

  /// Its hours, as `09:00 às 17:00`.
  String get hint => '$start às $end';
}

/// The preset that goes from [start] to [end], or null when there is none.
DayPreset? presetOf(ClockTime? start, ClockTime? end) {
  return DayPreset.values
      .where((preset) => preset.start == start && preset.end == end)
      .firstOrNull;
}
