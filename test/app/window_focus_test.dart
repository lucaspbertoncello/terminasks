import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/board_screen.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/clock/moved_clock.dart';
import '../support/input/focus_task.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/motion/last_minute.dart';
import '../support/platform/on_windows.dart';
import '../support/platform/window_ways.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _sunday = Day(2026, 12, 27);

/// An open task and a done one, which the next day does not show, nor the next
/// week. That day has its own.
final List<Task> _tasks = [
  timedTask('early', start: 9, end: 10, day: _sunday),
  timedTask('next', start: 14, end: 15, day: _sunday.addDays(1)),
  timedTask(
    'gone',
    start: 11,
    end: 12,
    day: _sunday,
  ).copyWith(status: TaskStatus.done),
];

/// Shows [view] a minute before the next day, on a sunday, with the focus on
/// the task [id], where it went from the one called `early`.
Future<(ProviderContainer, MovedClock)> _pumpWith(
  WidgetTester tester,
  AppView view, {
  required String id,
}) async {
  // In a test, the focus only follows the window after it is asked to.
  FocusManager.instance.listenToApplicationLifecycleChangesIfSupported();
  final (container, clock) = await pumpLastMinute(
    tester,
    view: view,
    start: DateTime(2026, 12, 27, 23, 59),
    tasks: _tasks,
  );
  await focusTask(tester, 'early');
  await focusTask(tester, id);
  container.read(selectedTaskProvider.notifier).select(id);
  await tester.pump();
  return (container, clock);
}

/// The card of the task [id] on the board, or its item in the agenda.
Finder _itemOf(AppView view, String id) {
  if (view == AppView.board) {
    return cardPart(id);
  }
  final block = agendaBlock(id);
  return block.evaluate().isEmpty ? agendaChip(id) : block;
}

void main() {
  for (final view in [AppView.board, AppView.agenda]) {
    for (final (:name, :leave, :comeBack) in windowWays) {
      testWidgets('on the ${view.name}, told of $name, the keys are back with '
          'the window though the day turned and took who had the focus, and '
          'nobody else is chosen', (tester) async {
        final (container, clock) = await _pumpWith(tester, view, id: 'gone');
        final chosen = <String?>[];
        container.listen(selectedTaskProvider, (_, id) => chosen.add(id));

        await leave(tester);
        await clock.pass(tester, DateTime(2026, 12, 28));
        await waitForDatabase(tester);
        await settleTurn(tester);
        await comeBack(tester);
        await settleTurn(tester);

        expect(_itemOf(view, 'gone'), findsNothing);
        expect(_itemOf(view, 'early'), findsOneWidget);
        final frame = FocusScope.of(tester.element(find.byType(BoardScreen)));
        expect(FocusManager.instance.primaryFocus, frame);
        expect(chosen.nonNulls, isEmpty);

        expect(await pressCharacter(tester, 'j'), isTrue);
        await tester.pump();
        final next = container.read(selectedTaskProvider);
        expect(next, isIn(['early', 'next']));
        expect(hasFocus(tester, _itemOf(view, '$next')), isTrue);
        await letNoticesLeave(tester);
      }, variant: onWindows);

      testWidgets('on the ${view.name}, told of $name, who had the focus has '
          'it again when the window is back', (tester) async {
        await _pumpWith(tester, view, id: 'gone');
        final focused = FocusManager.instance.primaryFocus;
        expect(hasFocus(tester, _itemOf(view, 'gone')), isTrue);

        await leave(tester);
        expect(FocusManager.instance.primaryFocus, isNot(focused));
        await comeBack(tester);
        await tester.pump();

        expect(FocusManager.instance.primaryFocus, focused);
      }, variant: onWindows);
    }
  }
}
