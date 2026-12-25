import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/week_places.dart';

void main() {
  final thursday = Day(2026, 12, 24);

  for (final (day, place) in [
    (Day(2026, 12, 26), 'day:2026-12-26'),
    (Day(2026, 12, 21), 'day:2026-12-21'),
    (Day(2026, 12, 27), 'day:2026-12-27'),
    (Day(2026, 12, 28), 'week:next'),
    (Day(2026, 12, 20), 'week:previous'),
  ]) {
    test('in the week of 2026-12-24, $place leads to $day', () {
      expect(placeTowards(day, openDay: thursday), place);
    });
  }
}
