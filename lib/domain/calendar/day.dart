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

  const Day._(this.year, this.month, this.dayOfMonth);

  static final RegExp _format = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// The last year that fits in the four digits of the [code].
  static const int _lastYear = 9999;

  /// From 0 to 9999.
  final int year;

  /// From 1, January, to 12.
  final int month;

  /// From 1 to the length of the month.
  final int dayOfMonth;

  /// Reads a [code], or returns null when [text] is not one.
  static Day? tryParse(String text) {
    if (!_format.hasMatch(text)) {
      return null;
    }
    final [year, month, day] = text.split('-').map(int.parse).toList();
    return tryFrom(year, month, day);
  }

  /// The day of these numbers, or null when it does not exist.
  static Day? tryFrom(int year, int month, int day) {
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
    final yearCode = '$year'.padLeft(4, '0');
    final monthCode = '$month'.padLeft(2, '0');
    final dayCode = '$dayOfMonth'.padLeft(2, '0');
    return '$yearCode-$monthCode-$dayCode';
  }

  // In UTC, where no day has 23 or 25 hours: a change of the local clock would
  // eat a day or repeat one.
  DateTime get _atUtc => DateTime.utc(year, month, dayOfMonth);

  /// From 1, Monday, to 7, Sunday.
  int get weekday => _atUtc.weekday;

  /// The day that comes [count] days later, or earlier when it is negative.
  ///
  /// Throws an [ArgumentError] past the year 9999 or before the year 0.
  Day addDays(int count) {
    return Day.of(DateTime.utc(year, month, dayOfMonth + count));
  }

  /// How many days there are up to [other], negative when it is earlier.
  int daysUntil(Day other) => other._atUtc.difference(_atUtc).inDays;

  /// Whether this day comes before [other].
  bool isBefore(Day other) => compareTo(other) < 0;

  /// Whether this day comes after [other].
  bool isAfter(Day other) => compareTo(other) > 0;

  /// The Monday of the week of this day.
  Day get weekStart => addDays(DateTime.monday - weekday);

  /// The first day of the month of this day.
  Day get monthStart => Day(year, month, 1);

  /// The last day of the month of this day.
  // The day 0 of a month is the last one of the month before it.
  Day get monthEnd => Day.of(DateTime.utc(year, month + 1, 0));

  // The three numbers in a row, as 20261224. Days are compared and looked up by
  // the thousand in a year of tasks: writing the code each time costs too much.
  int get _number => (year * 100 + month) * 100 + dayOfMonth;

  @override
  int compareTo(Day other) => _number.compareTo(other._number);

  @override
  bool operator ==(Object other) => other is Day && other._number == _number;

  @override
  int get hashCode => _number.hashCode;

  @override
  String toString() => code;
}
