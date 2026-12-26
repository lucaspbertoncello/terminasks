import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../../support/tasks/sample_task.dart';

void main() {
  test('it says the whole name of the day and the hours, and no date', () {
    final task = sampleTask().copyWith(title: 'Comprar pão');

    expect(
      rescheduledAnnouncement(
        task,
        day: Day(2026, 12, 25),
        times: TaskTimes(ClockTime(14, 0), ClockTime(15, 0)),
      ),
      'Comprar pão: sexta-feira, das 14:00 às 15:00.',
    );
  });

  test('it says the day and the hours that it is given, not the ones of the '
      'task', () {
    expect(
      rescheduledAnnouncement(
        sampleTask(),
        day: Day(2026, 12, 22),
        times: TaskTimes(ClockTime(22, 45), ClockTime(23, 59)),
      ),
      'Regar as plantas: terça-feira, das 22:45 às 23:59.',
    );
  });

  test('a day that is gone is told in the words of today', () {
    expect(
      droppedOnPastDayText,
      'esse dia já passou: a tarefa foi para o atraso de hoje',
    );
  });
}
