import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/ringed_item.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/agenda_tasks.dart';

final List<Task> _apart = [
  timedTask('b', start: 9, end: 10),
  timedTask('c', start: 11, end: 12),
];

final List<Task> _crossed = [
  timedTask('b', start: 9, end: 11),
  timedTask('c', start: 10, end: 12),
];

/// From the first block, by its box, to the second one.
Future<void> _tabToSecond(WidgetTester tester) async {
  await pressCharacter(tester, 'g');
  await tester.pump();
  await pressTab(tester);
  await pressTab(tester);
}

/// From the first block to the second one, at once.
Future<void> _jumpToSecond(WidgetTester tester) async {
  await pressCharacter(tester, 'g');
  await pressCharacter(tester, 'G');
}

void main() {
  for (final (way, goToSecond) in [
    ('Tab', _tabToSecond),
    ('G', _jumpToSecond),
  ]) {
    for (final (window, tasks) in [
      (const Size(980, 640), _apart),
      (const Size(1920, 1080), _crossed),
    ]) {
      testWidgets(
        'back from the block that $way went to, on the box of the one '
        'before, another day takes the box away and the focus stays with the '
        'task, in $window',
        (tester) async {
          final container = await pumpAgendaDay(
            tester,
            tasks: tasks,
            physicalSize: window,
          );
          await goToSecond(tester);
          await tester.pump();
          expect(container.read(selectedTaskProvider), 'c');
          await pressWithShift(tester, LogicalKeyboardKey.tab);
          await tester.pump();
          final box = Focus.of(tester.element(agendaBlock('b', 'box')));
          expect(box.hasPrimaryFocus, isTrue);

          await pressCharacter(tester, ']');
          await settleLayer(tester);

          expect(agendaBlock('b', 'box'), findsNothing);
          expect(container.read(selectedTaskProvider), 'b');
          expect(hasFocus(tester, agendaBlock('b')), isTrue);
          expect(await isRinged(tester, agendaBlock('b')), isTrue);
          expect(await isRinged(tester, agendaBlock('c')), isFalse);

          await pressCharacter(tester, 'x');
          await settleLayer(tester);
          final week = container.read(agendaProvider).value;
          expect(week?.taskOf('b')?.status, TaskStatus.done);
          expect(week?.taskOf('c')?.status, TaskStatus.todo);
        },
        variant: onWindows,
      );
    }
  }

  testWidgets(
    'the box of a late task in its strip keeps the focus when another '
    'day is opened, and its plate does not get it',
    (tester) async {
      await pumpAgendaDay(
        tester,
        tasks: [lateTask('owed', from: Day(2026, 12, 22))],
      );
      expect(agendaBlock('owed'), findsOneWidget);
      final box = agendaChip('owed', 'box');
      final focus = Focus.of(tester.element(box))..requestFocus();
      await tester.pump();

      await pressCharacter(tester, ']');
      await settleLayer(tester);

      expect(focus.hasPrimaryFocus, isTrue);
      expect(hasFocus(tester, agendaChip('owed')), isTrue);
    },
    variant: onWindows,
  );
}
