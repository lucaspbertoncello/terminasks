import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import 'oracle_tasks.dart';

void main() {
  test('oracleTask puts each value in its field', () {
    final task = oracleTask({
      'id': 't9',
      'title': 'Podar a cerca',
      'description': 'A dos fundos.',
      'day': '2026-12-24',
      'dueDay': '2026-12-23',
      'startTime': '09:00',
      'endTime': '10:30',
      'hasNoTime': false,
      'status': 'done',
      'priority': 4,
      'position': 1.5,
      'categoryId': 'c1',
      'lateFromDay': '2026-12-22',
      'doneOnDay': '2026-12-21',
      'routineId': 'r1',
    });

    expect(
      task,
      Task(
        id: 't9',
        title: 'Podar a cerca',
        description: 'A dos fundos.',
        day: Day(2026, 12, 24),
        dueDay: Day(2026, 12, 23),
        startTime: ClockTime(9, 0),
        endTime: ClockTime(10, 30),
        hasNoTime: false,
        status: TaskStatus.done,
        priority: TaskPriority.extreme,
        position: 1.5,
        categoryId: 'c1',
        noteId: null,
        lateFromDay: Day(2026, 12, 22),
        doneOnDay: Day(2026, 12, 21),
        routineId: 'r1',
      ),
    );
  });

  test('oracleTime takes a blank field as no time', () {
    expect(oracleTime(null), isNull);
    expect(oracleTime(''), isNull);
    expect(oracleTime('09:05'), ClockTime(9, 5));
  });

  test('oracleTime refuses a text that is not a time', () {
    expect(() => oracleTime('9h'), throwsFormatException);
  });
}
