import 'package:terminasks/domain/calendar/calendar_names.dart';

/// How the seven days of the week read together.
const String everyDayText = 'todo dia';

/// How the days from Monday to Friday read together.
const String workdaysText = 'seg a sex';

const String _weekendText = 'sáb e dom';

/// The days of the week a routine falls on, from 1, Monday, to 7, Sunday.
final class Weekdays {
  /// The [days], where a repeated one counts once.
  ///
  /// Throws an [ArgumentError] when one of them is not from 1 to 7.
  factory Weekdays(Iterable<int> days) {
    var bits = 0;
    for (final day in days) {
      RangeError.checkValueInInterval(
        day,
        DateTime.monday,
        DateTime.sunday,
        'days',
      );
      bits |= 1 << day;
    }
    return Weekdays._(bits);
  }

  const Weekdays._(this._bits);

  /// The seven days.
  static final Weekdays everyDay = Weekdays(const [1, 2, 3, 4, 5, 6, 7]);

  /// Monday to Friday.
  static final Weekdays workdays = Weekdays(const [1, 2, 3, 4, 5]);

  static final Weekdays _weekend = Weekdays(const [6, 7]);

  // One bit for each day.
  final int _bits;

  /// The days, from Monday to Sunday.
  List<int> get inOrder => [
    for (var day = DateTime.monday; day <= DateTime.sunday; day++)
      if (contains(day)) day,
  ];

  /// Whether there is no day.
  bool get isEmpty => _bits == 0;

  /// Whether [weekday] is one of the days.
  bool contains(int weekday) => _bits & (1 << weekday) != 0;

  /// These days with [weekday] added, or taken out when it is one of them.
  Weekdays toggled(int weekday) {
    if (contains(weekday)) {
      return Weekdays(inOrder.where((day) => day != weekday));
    }
    return Weekdays([...inOrder, weekday]);
  }

  /// The days in words, as `seg, qua, sex`.
  String get text {
    if (this == everyDay) {
      return everyDayText;
    }
    if (this == workdays) {
      return workdaysText;
    }
    if (this == _weekend) {
      return _weekendText;
    }
    return inOrder.map(weekdayShort).join(', ');
  }

  @override
  bool operator ==(Object other) => other is Weekdays && other._bits == _bits;

  @override
  int get hashCode => _bits.hashCode;

  @override
  String toString() => 'Weekdays($inOrder)';
}
