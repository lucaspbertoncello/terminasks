import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/edit_routine.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_draft.dart';

final Day _today = Day(2026, 12, 24);

RoutineSave? _edit(Day openDay, TaskDraft draft) {
  return editRoutine(
    occurrenceOf(samplePart(), openDay),
    draft,
    Weekdays.everyDay,
    parts: [samplePart()],
    newPartId: 'p2',
    today: _today,
  );
}

void main() {
  test('refuses a draft with no title', () {
    expect(_edit(_today, sampleDraft(title: '  ')), isNull);
  });

  test('leaves the open day as it was when it is gone', () {
    final openDay = Day(2026, 12, 23);

    expect(_edit(openDay, sampleDraft(day: openDay))?.change.updated, isEmpty);
  });

  test('leaves the open day with no start, though the routine gets one', () {
    final times = TaskTimes(null, ClockTime(18, 0));

    final change = _edit(_today, sampleDraft(times: times))?.change;

    expect(change?.updated.single.startTime, isNull);
    expect(change?.updated.single.endTime, ClockTime(18, 0));
    expect(change?.parts.last.content.startTime, ClockTime(17, 0));
    expect(change?.parts.last.content.endTime, ClockTime(18, 0));
  });
}
