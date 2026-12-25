import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/quick_add/quick_times.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

void main() {
  for (final (typed, start, end) in [
    ('9', '09:00', '10:00'),
    ('16', '16:00', '17:00'),
    ('9h', '09:00', '10:00'),
    ('9H30', '09:30', '10:30'),
    ('9:30', '09:30', '10:30'),
    ('09:05', '09:05', '10:05'),
    ('23:30', '23:30', '23:59'),
  ]) {
    test('"$typed" alone is a block of one hour, up to 23:59', () {
      expect(readQuickTimes(typed), _times(start, end));
    });
  }

  for (final (typed, start, end) in [
    ('14-15:30', '14:00', '15:30'),
    ('14h-15H30', '14:00', '15:30'),
    ('0-0:01', '00:00', '00:01'),
  ]) {
    test('"$typed" is a block with both ends', () {
      expect(readQuickTimes(typed), _times(start, end));
    });
  }

  for (final (typed, start, end) in [
    ('expediente', '09:00', '17:00'),
    ('EXP', '09:00', '17:00'),
    ('ex', '09:00', '17:00'),
    ('manhã', '08:00', '12:00'),
    ('ma', '08:00', '12:00'),
    ('tarde', '13:00', '18:00'),
    ('no', '18:00', '22:00'),
  ]) {
    test('"$typed" starts the name of a ready-made stretch', () {
      expect(readQuickTimes(typed), _times(start, end));
    });
  }

  for (final typed in ['qualquer', 'qu', '8-23:59']) {
    test('"$typed" is any time of the day', () {
      expect(readQuickTimes(typed), TaskTimes.anyTime);
    });
  }

  test('"23:59" is only a deadline, with no start', () {
    expect(readQuickTimes('23:59'), TaskTimes(null, ClockTime(23, 59)));
  });

  for (final typed in [
    '',
    'e',
    'tardes',
    'rde',
    'ite',
    'abc',
    '24',
    '25',
    '10:60',
    '9:3',
    '1430',
    '14.30',
    '15-14',
    '14-14',
    '9-10-11',
    '-9',
    '9-',
    '9-tarde',
  ]) {
    test('"$typed" is no time', () {
      expect(readQuickTimes(typed), isNull);
    });
  }
}

TaskTimes _times(String start, String end) {
  return TaskTimes(ClockTime.tryParse(start), ClockTime.tryParse(end));
}
