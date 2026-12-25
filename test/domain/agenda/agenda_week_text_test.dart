import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_week_text.dart';
import 'package:terminasks/domain/calendar/day.dart';

void main() {
  test('the week goes from its Monday to its Sunday', () {
    expect(agendaWeekText(Day(2026, 12, 3)), '30 nov a 6 dez');
  });

  test('any day of a week that crosses the year tells the same week', () {
    expect(agendaWeekText(Day(2027, 1, 3)), '28 dez a 3 jan');
  });
}
