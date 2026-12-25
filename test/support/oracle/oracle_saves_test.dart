import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import 'oracle_saves.dart';

void main() {
  test('there are 36 saves of today app to compare with', () {
    expect(
      {
        for (final action in OracleSaveAction.values)
          action.name: oracleSaves(action).length,
      },
      {
        'create': 5,
        'onlyThisDay': 5,
        'all': 11,
        'stop': 5,
        'onlyThisDayOut': 2,
        'repeat': 8,
      },
    );
  });

  test('reads what the form said and what was saved', () {
    final save = oracleSaves(OracleSaveAction.repeat).first;

    expect(save.name, 'comum vira fixa: é a primeira');
    expect(save.today, Day(2026, 12, 24));
    expect(save.open?.id, 't1');
    expect(save.draft.title, 'Regar tudo');
    expect(save.draft.description, 'Com o regador novo.');
    expect(save.draft.day, Day(2026, 12, 24));
    expect(save.draft.times, TaskTimes(ClockTime(11, 0), ClockTime(11, 30)));
    expect(save.draft.priority, TaskPriority.high);
    expect(save.draft.categoryId, isNull);
    expect(save.weekdays, Weekdays.workdays);
    expect(save.before.parts, isEmpty);
    expect(save.before.tasks.single.task.routineId, isNull);
    expect(save.after.parts.single.id, oracleNewId);
    expect(save.after.tasks.single.task.routineId, oracleNewId);
    expect(save.notice, 'virou tarefa fixa: seg a sex');
    expect(save.place, OracleNoticePlace.toast);
  });

  test('tells the removed tasks, and opens a day that nobody saved', () {
    final save = oracleSaves(OracleSaveAction.onlyThisDayOut).first;

    expect(save.open?.id, 'r1@2026-12-24');
    expect(save.open?.title, 'Regar as plantas');
    expect(save.before.tasks, isEmpty);
    expect(save.after.tasks.single.isRemoved, isTrue);
  });

  test('has no rule of a routine for a save of a single day', () {
    final save = oracleSaves(OracleSaveAction.onlyThisDay).first;

    expect(() => decideOracleSave(save), throwsArgumentError);
  });
}
