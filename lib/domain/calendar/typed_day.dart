import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/shared/plain_text/plain_text.dart';

// The last year that a typed day may have: the week of a day of the year 9999
// may end past what a Day holds, and so may the week that starts the year 0.
const int _lastTypedYear = 9998;

// A day as it is saved.
final RegExp _saved = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

// A day, a day and a month, or both and a year, with `/`, `.` or `-`.
final RegExp _written = RegExp(
  r'^(\d{1,2})(?:[/.-](\d{1,2})(?:[/.-](\d{2}|\d{4}))?)?$',
);

/// The day that was [typed], or null when it is no day.
///
/// `hoje`, `amanhã`, `ontem` and nothing count from [today]. A day with no
/// month or no year takes those of the [openDay].
Day? parseTypedDay(String typed, {required Day openDay, required Day today}) {
  final text = plainText(typed);
  return switch (text) {
    '' || 'hoje' => today,
    'amanha' => today.addDays(1),
    'ontem' => today.addDays(-1),
    _ => _savedDay(text) ?? _writtenDay(text, openDay),
  };
}

Day? _savedDay(String text) {
  final parts = _saved.firstMatch(text)?.groups([1, 2, 3]);
  if (parts case [final year?, final month?, final day?]) {
    return _dayOf(int.parse(year), int.parse(month), int.parse(day));
  }
  return null;
}

Day? _writtenDay(String text, Day openDay) {
  final parts = _written.firstMatch(text)?.groups([1, 2, 3]);
  if (parts case [final day?, final month, final year]) {
    return _dayOf(
      year == null ? openDay.year : _yearOf(year),
      month == null ? openDay.month : int.parse(month),
      int.parse(day),
    );
  }
  return null;
}

// Two digits are a year of this century.
int _yearOf(String digits) {
  return digits.length == 2 ? 2000 + int.parse(digits) : int.parse(digits);
}

Day? _dayOf(int year, int month, int day) {
  if (year < 1 || year > _lastTypedYear) {
    return null;
  }
  return Day.tryFrom(year, month, day);
}
