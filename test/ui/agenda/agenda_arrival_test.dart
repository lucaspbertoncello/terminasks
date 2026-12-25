import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/agenda_arrival.dart';

import '../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Day _yesterday = Day(2026, 12, 23);
final Day _friday = Day(2026, 12, 25);

AgendaWeek _week(List<Task> tasks, {Day? openDay}) {
  return agendaWeek(tasks, openDay: openDay ?? _today, today: _today);
}

Task _done(Task task) => task.copyWith(status: TaskStatus.done);

void main() {
  final open = sampleTask();
  final late = sampleTask().copyWith(lateFromDay: () => _yesterday);

  group('completedIn', () {
    for (final (name, before, after, completed) in [
      ('open and then done', [open], [_done(open)], {'t1'}),
      ('late, in a strip, and then done', [late], [_done(late)], {'t1'}),
      ('done already', [_done(open)], [_done(open)], <String>{}),
      ('open still', [open], [open], <String>{}),
      ('reopened', [_done(open)], [open], <String>{}),
      ('not on screen before', <Task>[], [_done(open)], <String>{}),
      ('gone', [open], <Task>[], <String>{}),
    ]) {
      test('a task $name: $completed', () {
        expect(completedIn(_week(after), before: _week(before)), completed);
      });
    }

    test('another week completes nothing', () {
      final lastWeek = Day(2026, 12, 17);
      final owed = late.copyWith(lateFromDay: () => lastWeek);

      expect(
        completedIn(
          _week([_done(owed)]),
          before: _week([owed], openDay: lastWeek),
        ),
        isEmpty,
      );
    });
  });

  group('focusOn', () {
    for (final (name, before, after, move) in [
      ('stays where it is', open, open, FocusMove.none),
      ('is done where it is', open, _done(open), FocusMove.none),
      (
        'changes its hours',
        open,
        open.copyWith(endTime: ClockTime(12, 0)),
        FocusMove.none,
      ),
      ('changes its day', open, open.copyWith(day: _friday), FocusMove.toTask),
      (
        'goes from the hours to a strip',
        open,
        open.copyWith(hasNoTime: true),
        FocusMove.toTask,
      ),
      ('is late and then done', late, _done(late), FocusMove.toTask),
      (
        'leaves the week',
        open,
        open.copyWith(day: Day(2027, 1, 4)),
        FocusMove.letGo,
      ),
    ]) {
      test('the focus on a task that $name: ${move.name}', () {
        expect(
          focusOn('t1', before: _week([before]), after: _week([after])),
          move,
        );
      });
    }

    test('from a block to the plate that it leaves in another day', () {
      final before = agendaWeek([open], openDay: _today, today: _today);
      final after = agendaWeek([open], openDay: _today, today: _friday);

      expect(focusOn('t1', before: before, after: after), FocusMove.toTask);
    });
  });
}
