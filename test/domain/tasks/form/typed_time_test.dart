import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/typed_time.dart';

void main() {
  for (final (typed, time) in [
    ('14', ClockTime(14, 0)),
    ('14h', ClockTime(14, 0)),
    ('14H', ClockTime(14, 0)),
    ('14:', ClockTime(14, 0)),
    ('9h30', ClockTime(9, 30)),
    ('930', ClockTime(9, 30)),
    ('09:30', ClockTime(9, 30)),
    ('1430', ClockTime(14, 30)),
    (' 7:5 ', ClockTime(7, 5)),
    ('14.30', ClockTime(14, 30)),
    ('14,30', ClockTime(14, 30)),
    ('9 30', ClockTime(9, 30)),
    ('0', ClockTime(0, 0)),
    ('23:59', ClockTime(23, 59)),
  ]) {
    test('"$typed" is $time', () {
      expect(parseTypedTime(typed), time);
    });
  }

  for (final typed in [
    '',
    '24',
    '25',
    '10:75',
    'abc',
    '12345',
    '10:300',
    ':30',
    '1:2:3',
  ]) {
    test('"$typed" is not a time', () {
      expect(parseTypedTime(typed), isNull);
    });
  }
}
