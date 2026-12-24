/// A time of the day in hours and minutes, with no day and no zone.
final class ClockTime implements Comparable<ClockTime> {
  /// Creates the time, or throws a [RangeError] when no clock shows it.
  factory ClockTime(int hour, int minute) {
    RangeError.checkValueInInterval(hour, 0, _lastHour, 'hour');
    RangeError.checkValueInInterval(minute, 0, _lastMinute, 'minute');
    return ClockTime._(hour, minute);
  }

  const ClockTime._(this._hour, this._minute);

  static final RegExp _format = RegExp(r'^\d{2}:\d{2}$');
  static const int _lastHour = 23;
  static const int _lastMinute = 59;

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

  @override
  int compareTo(ClockTime other) => code.compareTo(other.code);

  @override
  bool operator ==(Object other) => other is ClockTime && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
