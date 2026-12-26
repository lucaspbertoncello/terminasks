import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/whole_routine_scene.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_draft.dart';

const String _old = 'Regar as plantas';
const String _new = 'Regar tudo';

final _draft = sampleDraft(categoryId: 'c1');

/// What tells a part: its id, its two ends and its title.
typedef _Stretch = (String, Day, Day?, String);

List<_Stretch> _stretches(List<RoutinePart> parts) => [
  for (final part in parts)
    (part.id, part.sinceDay, part.untilDay, part.content.title),
];

void main() {
  final cutToday = <_Stretch>[
    ('p1', Day(2026, 12, 1), wholeYesterday, _old),
    ('new1', wholeToday, null, _new),
  ];

  test('it changes from today on, with the days asked for, and yesterday '
      'stays', () async {
    final scene = await wholeRoutineScene();

    expect(
      await scene.routineActions.saveWhole('r1', _draft, Weekdays.workdays),
      isNull,
    );

    final parts = await readParts(scene.database);
    expect(_stretches(parts), cutToday);
    expect(parts.last.content.weekdays, Weekdays.workdays);
    expect(parts.last.content.startTime, _draft.times.start);
    expect(await scene.titlesOn(wholeYesterday), [_old]);
    expect(await scene.titlesOn(wholeToday), [_new]);
    expect(await scene.titlesOn(Day(2026, 12, 26)), isEmpty);
  });

  testWidgets('it is told on the status bar for 1,8 s', (tester) async {
    final scene = await pumpUntilDone(tester, wholeRoutineScene);

    await pumpUntilDone(
      tester,
      () => scene.routineActions.saveWhole('r1', _draft, Weekdays.everyDay),
    );

    expect(scene.message?.text, 'salvo em todos');
    expect(scene.message?.kind, StatusMessageKind.success);
    expect(scene.toasts, isEmpty);
    await tester.pump(const Duration(milliseconds: 1799));
    expect(scene.message, isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.message, isNull);
  });

  test('with its day of today deleted, it changes all the same, and today '
      'stays without it', () async {
    final today = routineTaskOn(wholeToday);
    final scene = await wholeRoutineScene(tasks: [today], removed: {today.id});

    await scene.routineActions.saveWhole('r1', _draft, Weekdays.everyDay);

    expect(_stretches(await readParts(scene.database)), cutToday);
    expect(await scene.tasksOn(wholeToday), isEmpty);
    expect(await scene.titlesOn(wholeTomorrow), [_new]);
    expect(scene.message?.text, 'salvo em todos');
  });

  test('one that does not fall on today changes from today on', () async {
    final scene = await wholeRoutineScene(
      parts: [
        samplePart(weekdays: Weekdays([1])),
      ],
    );

    await scene.routineActions.saveWhole('r1', _draft, Weekdays([1]));

    expect(_stretches(await readParts(scene.database)), cutToday);
    expect(await scene.tasksOn(wholeToday), isEmpty);
    expect(await scene.titlesOn(wholeMonday), [_new]);
  });

  test('one that starts on 28/12 changes in place, with the task that its '
      'first day has', () async {
    final first = routineTaskOn(wholeMonday, isDone: true);
    final scene = await wholeRoutineScene(
      parts: [samplePart(sinceDay: wholeMonday)],
      tasks: [first],
    );

    await scene.routineActions.saveWhole('r1', _draft, Weekdays.everyDay);

    expect(_stretches(await readParts(scene.database)), [
      ('p1', wholeMonday, null, _new),
    ]);
    final [saved] = await scene.tasksOn(wholeMonday);
    expect((saved.title, saved.status), (_new, TaskStatus.done));
    expect(await scene.tasksOn(wholeToday), isEmpty);
  });

  test('a change that it already had to come takes this one too', () async {
    final scene = await wholeRoutineScene(
      parts: [
        samplePart(untilDay: Day(2026, 12, 27)),
        samplePart(id: 'p2', sinceDay: wholeMonday, title: 'Podar'),
      ],
    );

    await scene.routineActions.saveWhole('r1', _draft, Weekdays.everyDay);

    expect(_stretches(await readParts(scene.database)), [
      ('p1', Day(2026, 12, 1), wholeYesterday, _old),
      ('new1', wholeToday, Day(2026, 12, 27), _new),
      ('p2', wholeMonday, null, _new),
    ]);
  });

  test('the one of today that is done takes the change and stays '
      'done', () async {
    final today = routineTaskOn(wholeToday, isDone: true);
    final scene = await wholeRoutineScene(tasks: [today]);

    await scene.routineActions.saveWhole('r1', _draft, Weekdays.everyDay);

    final [saved] = await scene.tasksOn(wholeToday);
    expect(saved.id, today.id);
    expect(saved.title, _new);
    expect(saved.startTime, _draft.times.start);
    expect(saved.status, TaskStatus.done);
    expect(saved.doneOnDay, wholeToday);
  });

  test('the one of today that was an ordinary task takes the change with the '
      'id it has', () async {
    final scene = await wholeRoutineScene(
      parts: [samplePart(sinceDay: wholeToday)],
      tasks: [routineTaskOn(wholeToday, id: 't1')],
    );

    await scene.routineActions.saveWhole('r1', _draft, Weekdays.everyDay);

    final [saved] = await scene.tasksOn(wholeToday);
    expect((saved.id, saved.title), ('t1', _new));
  });

  test('with another routine on the same day, ahead of it, only the one asked '
      'for changes', () async {
    final scene = await twoRoutinesScene();
    expect(await scene.titlesOn(wholeToday), ['Varrer', _old]);

    await scene.routineActions.saveWhole('r1', _draft, Weekdays.everyDay);

    expect(_stretches(await readParts(scene.database)), [
      ('p0', Day(2026, 12, 1), null, 'Varrer'),
      ...cutToday,
    ]);
    final [first, second] = await scene.tasksOn(wholeToday);
    expect(first, sweepToday);
    expect((second.routineId, second.title), ('r1', _new));
  });

  test('the ordinary tasks of the day keep what they have', () async {
    final other = routineTaskOn(
      wholeToday,
      id: 't1',
    ).copyWith(routineId: () => null);
    final scene = await wholeRoutineScene(tasks: [other]);

    await scene.routineActions.saveWhole('r1', _draft, Weekdays.everyDay);

    expect(await scene.find('t1'), other);
  });

  test('the day of the draft does not count', () async {
    final draft = sampleDraft(categoryId: 'c1', day: Day(2026, 12, 20));
    final scene = await wholeRoutineScene();

    await scene.routineActions.saveWhole('r1', draft, Weekdays.everyDay);

    expect(_stretches(await readParts(scene.database)), cutToday);
    final [saved] = await scene.tasksOn(wholeToday);
    expect((saved.dueDay, saved.status), (wholeToday, TaskStatus.todo));
  });
}
