import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/compare_deadlines.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../../support/tasks/sample_task.dart';

Task _due(String id, int day, int hour) =>
    sampleTask(id: id)
        .copyWith(dueDay: Day(2026, 12, day), endTime: ClockTime(hour, 0));

void main() {
  test('the order is the day of the deadline, the hour and then the id', () {
    final tasks = [
      _due('a', 22, 8),
      _due('c', 21, 17),
      _due('b', 21, 17),
      _due('d', 21, 9),
    ]..sort(compareDeadlines);

    expect([for (final task in tasks) task.id], ['d', 'b', 'c', 'a']);
  });
}
