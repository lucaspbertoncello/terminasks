import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note_date_text.dart';

void main() {
  final today = Day(2026, 12, 24);

  // The moments are of the clock of the machine, and saved in UTC.
  for (final (name, changedAt, expected) in [
    ('late at night is still today', DateTime(2026, 12, 24, 23, 30), 'hoje'),
    ('early in the day is today', DateTime(2026, 12, 24, 0, 30), 'hoje'),
    ('the day before, in digits', DateTime(2026, 12, 23, 12), '23/12'),
    ('of any year', DateTime(2019, 12, 23, 12), '23/12'),
    ('this day of last year is not today', DateTime(2025, 12, 24), '24/12'),
    ('a day ahead, in digits', DateTime(2027, 1, 5, 12), '05/01'),
  ]) {
    test(name, () {
      expect(noteDateText(changedAt.toUtc(), today: today), expected);
    });
  }
}
