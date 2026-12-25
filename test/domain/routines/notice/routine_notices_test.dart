import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';

import '../../../support/oracle/oracle_saves.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  for (final (action, text) in [
    (OracleSaveAction.onlyThisDay, savedOnlyThisDayText),
    (OracleSaveAction.onlyThisDayOut, removedOnlyThisDayText),
  ]) {
    for (final save in oracleSaves(action)) {
      test('says it as today app: ${save.name}', () {
        expect(text, save.notice);
      });
    }
  }

  test('deletedNotice tells a fixed task from an ordinary one', () {
    final fixed = sampleTask().copyWith(routineId: () => 'r1');

    expect(deletedNotice(fixed), removedOnlyThisDayText);
    expect(deletedNotice(sampleTask()), deletedText);
  });

  test('asks for a day when none is marked', () {
    expect(missingDaysText, 'escolha pelo menos um dia para repetir');
  });

  test('says since when a routine starts only when it is to come', () {
    String noticeSince(Day day) => routineCreatedNotice(
      samplePart(sinceDay: day, weekdays: Weekdays([6, 7])),
      today: Day(2026, 12, 24),
    );

    expect(noticeSince(Day(2026, 12, 24)), 'tarefa fixa criada: sáb e dom');
    expect(
      noticeSince(Day(2027, 1, 2)),
      'tarefa fixa criada: sáb e dom, a partir de sáb 2',
    );
  });
}
