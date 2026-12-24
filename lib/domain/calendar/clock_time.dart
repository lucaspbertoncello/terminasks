/// A time of the day in hours and minutes, with no day and no zone.
final class ClockTime implements Comparable<ClockTime> {
  /// Creates the time, or throws a [RangeError] when no clock shows it.
  factory ClockTime(int hour, int minute) {
    RangeError.checkValueInInterval(hour, 0, _lastHour, 'hour');
    RangeError.checkValueInInterval(minute, 0, _lastMinute, 'minute');
    return ClockTime._(hour, minute);
  }

  /// The time at [minuteOfDay], or a [RangeError] when it is out of the day.
  factory ClockTime.ofMinute(int minuteOfDay) {
    RangeError.checkValueInInterval(
      minuteOfDay,
      0,
      _lastHour * _minutesInHour + _lastMinute,
      'minuteOfDay',
    );
    return ClockTime._(
      minuteOfDay ~/ _minutesInHour,
      minuteOfDay % _minutesInHour,
    );
  }

  const ClockTime._(this._hour, this._minute);

  static final RegExp _format = RegExp(r'^\d{2}:\d{2}$');
  static const int _lastHour = 23;
  static const int _lastMinute = 59;
  static const int _minutesInHour = 60;

  final int _hour;
  final int _minute;

  /// Reads a [code], or returns null when [text] is not one.
  static ClockTime? tryParse(String text) {
    if (!_format.hasMatch(text)) {
      return null;
    }
    final [hour, minute] = text.split(':').map(int.parse).toList();
    if (hour > _lastHour || minute > _lastMinute) {
      return null;
    }
    return ClockTime._(hour, minute);
  }

  /// The time as `HH:MM`, the form in which it is saved.
  String get code {
    return '${'$_hour'.padLeft(2, '0')}:${'$_minute'.padLeft(2, '0')}';
  }

  /// How many minutes of the day came before it, from 0 to 1439.
  int get minuteOfDay => _hour * _minutesInHour + _minute;

  /// Whether this time comes before [other].
  bool isBefore(ClockTime other) => compareTo(other) < 0;

  @override
  int compareTo(ClockTime other) => code.compareTo(other.code);

  @override
  bool operator ==(Object other) => other is ClockTime && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
