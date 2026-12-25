import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';

import '../support/fakes/slow_tasks_repository.dart';
import '../support/input/click_on.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

const Duration _frame = Duration(milliseconds: 20);

/// How wide the box is at most when it does not pop: under the mouse.
const double _underMouse = 13 * 1.08 + 0.01;

final Day _thisThursday = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);

/// How often [box] jumps in [frames] frames.
Future<int> _popsOf(WidgetTester tester, Finder box, {int frames = 60}) async {
  var pops = 0;
  var wasLarge = false;
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(_frame);
    final isLarge =
        box.evaluate().isNotEmpty && tester.getRect(box).width > _underMouse;
    if (isLarge && !wasLarge) {
      pops++;
    }
    wasLarge = isLarge;
  }
  return pops;
}

void main() {
  testWidgets('a box that completes its task pops once', (tester) async {
    await pumpAgendaDay(tester, tasks: [sampleTask()]);
    final box = agendaBlock('t1', 'box');

    await clickOn(tester, box);
    expect(await _popsOf(tester, box), 1);
  }, variant: onWindows);

  testWidgets('completed by the keys, it pops the same', (tester) async {
    final container = await pumpAgendaDay(tester, tasks: [sampleTask()]);

    final toggled = container.read(taskActionsProvider).toggle('t1');

    expect(await _popsOf(tester, agendaBlock('t1', 'box')), 1);
    await toggled;
  }, variant: onWindows);

  testWidgets('one that is reopened does not pop', (tester) async {
    await pumpAgendaDay(tester, tasks: [sampleTask()]);
    final box = agendaBlock('t1', 'box');
    await clickOn(tester, box);
    await _popsOf(tester, box);

    await clickOn(tester, box);

    expect(await _popsOf(tester, box), 0);
    expect(find.bySemanticsLabel('Concluir: Regar as plantas'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('one that is reopened in the middle of the pop does not pop '
      'where it goes', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [lateTask('owed', from: Day(2026, 12, 17))],
    );
    await clickOn(tester, agendaChip('owed', 'box'));
    await waitForDatabase(tester);
    await tester.pump(const Duration(milliseconds: 50));

    await clickOn(tester, agendaBlock('owed', 'box'));
    await waitForDatabase(tester);

    expect(await _popsOf(tester, agendaChip('owed', 'box')), 0);
    expect(agendaChip('owed'), findsOneWidget);
  }, variant: onWindows);

  testWidgets(
    'with the week 400 ms behind the write, there is a single pop, in '
    'the new place',
    (tester) async {
      final delay = ReadingDelay();
      await pumpAgendaDay(
        tester,
        tasks: [lateTask('owed', from: Day(2026, 12, 17))],
        overrides: [slowTasksRepository(delay)],
      );
      delay.time = const Duration(milliseconds: 400);
      await waitForDatabase(tester);

      await clickOn(tester, agendaChip('owed', 'box'));
      expect(await _popsOf(tester, agendaChip('owed', 'box'), frames: 15), 0);
      expect(agendaChip('owed'), findsOneWidget);

      expect(await _popsOf(tester, agendaBlock('owed', 'box')), 1);
      expect(agendaChip('owed'), findsNothing);
    },
    variant: onWindows,
  );

  testWidgets('leaving the week in the middle of the pop and coming back does '
      'not start it again', (tester) async {
    await pumpAgendaDay(tester, tasks: [sampleTask()]);
    final box = agendaBlock('t1', 'box');
    await clickOn(tester, box);
    await waitForDatabase(tester);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.getRect(box).width, greaterThan(_underMouse));

    await openInAgenda(tester, _friday.addDays(7));
    await openInAgenda(tester, _thisThursday);

    expect(tester.getRect(box).width, lessThan(_underMouse));
    expect(await _popsOf(tester, box), 0);
  }, variant: onWindows);
}
