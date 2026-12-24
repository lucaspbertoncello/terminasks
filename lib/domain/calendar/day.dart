/// A day of the calendar, with no time and no zone.
final class Day implements Comparable<Day> {
  /// Creates the day, or throws an [ArgumentError] when it does not exist.
  factory Day(int year, int month, int day) {
    if (!_exists(year, month, day)) {
      throw ArgumentError('There is no day $year-$month-$day.');
    }
    return Day._(year, month, day);
  }

  /// The day that [moment] shows, in the zone it is in.
  ///
  /// The database gives instants in UTC: call `toLocal()` on them first.
  factory Day.of(DateTime moment) {
    return Day(moment.year, moment.month, moment.day);
  }

  const Day._(this._year, this._month, this._day);

  static final RegExp _format = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// The last year that fits in the four digits of the [code].
  static const int _lastYear = 9999;

  final int _year;
  final int _month;
  final int _day;

  /// Reads a [code], or returns null when [text] is not one.
  static Day? tryParse(String text) {
    if (!_format.hasMatch(text)) {
      return null;
    }
    final [year, month, day] = text.split('-').map(int.parse).toList();
    return _exists(year, month, day) ? Day._(year, month, day) : null;
  }

  static bool _exists(int year, int month, int day) {
    // DateTime turns a day that does not exist into another one.
    final date = DateTime.utc(year, month, day);
    return year >= 0 &&
        year <= _lastYear &&
        date.month == month &&
        date.day == day;
  }

  /// The day as `YYYY-MM-DD`, the form in which it is saved.
  String get code {
    final year = '$_year'.padLeft(4, '0');
    final month = '$_month'.padLeft(2, '0');
    final day = '$_day'.padLeft(2, '0');
    return '$year-$month-$day';
  }

  @override
  int compareTo(Day other) => code.compareTo(other.code);

  @override
  bool operator ==(Object other) => other is Day && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
