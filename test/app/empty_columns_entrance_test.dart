import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

import '../support/motion/reduce_motion.dart';
import '../support/motion/seen_through_fades.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_columns.dart';
import '../support/tasks/tasks_in_a_row.dart';

const Set<TaskStatus> _empty = {TaskStatus.doing, TaskStatus.done};

/// Shows the board in place of the agenda, with nothing in the [_empty] columns.
Future<void> _comeBack(WidgetTester tester) async {
  await pumpAgendaDay(tester, tasks: tasksInARow(TaskStatus.todo, 2));
  tester.container().read(viewActionsProvider).show(AppView.board);
  await tester.pump();
  expect(agendaPane, findsNothing);
}

void _expectSeen(WidgetTester tester, double seen) {
  for (final status in _empty) {
    final note = find.descendant(
      of: columnOf(status),
      matching: find.byKey(const ValueKey('empty')),
    );
    expect(
      seenThroughFades(tester, note),
      closeTo(seen, 0.001),
      reason: status.code,
    );
  }
}

void main() {
  testWidgets('on the board that comes back from the agenda, the text of the '
      'empty columns comes from transparent, in 320 ms after 80', (
    tester,
  ) async {
    await _comeBack(tester);

    _expectSeen(tester, 0);
    for (final (wait, seen) in const [
      (80, 0.0),
      (160, 0.5),
      (150, 310 / 320),
      (10, 1.0),
    ]) {
      await tester.pump(Duration(milliseconds: wait));
      _expectSeen(tester, seen);
    }
  }, variant: onWindows);

  testWidgets('with motion reduced it is whole at once', (tester) async {
    reduceMotion(tester);

    await _comeBack(tester);

    _expectSeen(tester, 1);
  }, variant: onWindows);
}
