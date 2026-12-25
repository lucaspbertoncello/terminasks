import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_heat_tasks.dart';
import '../../support/oracle/oracle_heatmap.dart';
import '../../support/tasks/sample_task.dart';

final Day _day = sampleTask().day;

Task _done(String id, {int startHour = 9, ClockTime? end}) {
  return sampleTask(id: id).copyWith(
    status: TaskStatus.done,
    startTime: () => ClockTime(startHour, 0),
    endTime: end,
  );
}

HeatDay _only(List<Task> tasks, {Set<String> categoryIds = const {}}) {
  return heatDays(tasks, categoryIds: categoryIds)[_day]!;
}

HeatDay _expected(List<Object?> row) {
  return HeatDay(
    total: row[1] as int,
    done: row[2] as int,
    minutes: row[3] as int,
    doneByCategory: (row[4] as Map<String, Object?>).cast<String, int>(),
  );
}

void main() {
  test('a year of today app gives the same 254 days, and none more', () {
    final days = heatDays(
      oracleHeatTasks(),
      categoryIds: oracleHeatCategoryIds(),
    );
    final first = Day(2026, 1, 1);
    final last = Day(2026, 12, 24);
    final rows = oracleHeatRows('days');

    expect(rows, hasLength(254));
    expect(
      {
        for (final MapEntry(:key, :value) in days.entries)
          if (!key.isBefore(first) && !key.isAfter(last)) key: value,
      },
      {for (final row in rows) oracleDay(row[0]): _expected(row)},
    );
  });

  test('each day holds its own tasks', () {
    final other = sampleTask(id: 't2').copyWith(day: Day(2026, 12, 23));

    final days = heatDays([sampleTask(), other], categoryIds: const {});

    expect(days.keys, unorderedEquals([_day, other.day]));
    expect(days[_day]!.total, 1);
  });

  test('there is no day without a task', () {
    expect(heatDays(const [], categoryIds: const {}), isEmpty);
  });

  test('every task counts in the total, and only the done ones are done', () {
    final day = _only([
      sampleTask(),
      sampleTask(id: 't2').copyWith(status: TaskStatus.doing),
      sampleTask(id: 't3').copyWith(status: TaskStatus.late),
      _done('t4'),
    ]);

    expect((day.total, day.done, day.minutes), (4, 1, 60));
    expect(day.doneByCategory, {'none': 1});
  });

  test('the minutes go from the start to the deadline of the done ones', () {
    final day = _only([
      _done('t1'),
      _done('t2', end: ClockTime(11, 30)),
      _done('t3').copyWith(hasNoTime: true),
    ]);

    expect(day.minutes, 60 + 150);
  });

  test('a done task with only a deadline adds no minute', () {
    final task = _done('t1').copyWith(startTime: () => null);

    expect(_only([task]).minutes, 0);
  });

  test('an end before the start adds nothing and takes nothing away', () {
    final backwards = _done('t2', startHour: 15, end: ClockTime(14, 0));

    expect(_only([_done('t1'), backwards]).minutes, 60);
  });

  test('a category that was deleted counts as none', () {
    final day = _only(
      [
        _done('t1').copyWith(categoryId: () => 'home'),
        _done('t2').copyWith(categoryId: () => 'gone'),
        _done('t3'),
      ],
      categoryIds: const {'home'},
    );

    expect(day.doneByCategory, {'home': 1, 'none': 2});
  });

  test('two days with the same numbers are equal', () {
    HeatDay day({int total = 2, int minutes = 30, int home = 1}) => HeatDay(
      total: total,
      done: 1,
      minutes: minutes,
      doneByCategory: {'home': home},
    );

    expect(day(), day());
    expect(day().hashCode, day().hashCode);
    expect(day(), isNot(day(total: 3)));
    expect(day(), isNot(day(minutes: 31)));
    expect(day(), isNot(day(home: 2)));
    expect(day(), isNot(HeatDay.none));
  });

  test('a day with one more category is not equal to the day without it', () {
    HeatDay day(Map<String, int> doneByCategory) =>
        HeatDay(total: 2, done: 2, minutes: 0, doneByCategory: doneByCategory);
    final one = day({'home': 1});
    final two = day({'home': 1, 'work': 1});

    expect(one, isNot(two));
    expect(two, isNot(one));
  });

  test('the categories of a day that was added up cannot be changed', () {
    final day = _only([_done('t1')]);

    expect(() => day.doneByCategory['none'] = 9, throwsUnsupportedError);
  });

  test('the day with no task has nothing', () {
    const none = HeatDay.none;

    expect((none.total, none.done, none.minutes), (0, 0, 0));
    expect(none.doneByCategory, isEmpty);
  });
}
