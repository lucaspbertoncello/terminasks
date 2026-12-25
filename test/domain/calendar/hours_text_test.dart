import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/hours_text.dart';

void main() {
  test('writes the start and the end', () {
    expect(hoursText(ClockTime(6, 0), ClockTime(7, 15)), '06:00–07:15');
  });

  test('writes only the end when there is no start', () {
    expect(hoursText(null, ClockTime(20, 0)), '20:00');
  });
}
