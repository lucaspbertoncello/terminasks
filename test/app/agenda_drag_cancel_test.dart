import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/shell/window_cursor_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/drag/block_in_hand.dart';
import '../support/fakes/watched_tasks_repository.dart';
import '../support/input/has_focus.dart';
import '../support/platform/on_windows.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _friday = Day(2026, 12, 25);

/// The views of the app, one of which may also leave with nobody asking.
class _LeavingView extends ViewNotifier {
  void leave() => state = AppView.board;
}

/// Shows the block of `noon`, which a drag takes to friday.
Future<(ProviderContainer, BlockInHand)> _pumpOnTheWay(
  WidgetTester tester,
) async {
  final container = await pumpAgendaDay(
    tester,
    tasks: [timedTask('noon', start: 12, end: 14)],
    overrides: [
      watchedTasksRepository(),
      viewProvider.overrideWith(_LeavingView.new),
    ],
  );
  final hand = await BlockInHand.take(tester, 'noon');
  await hand.bringToDay(_friday, down: 4 * quarterHeight);
  expect(agendaTargetOf(tester), '2026-12-25 13:00-15:00');
  return (container, hand);
}

Future<void> _pressEscape(WidgetTester tester, BlockInHand _) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pump();
}

/// Expects the drag to be over with nothing saved, also after the mouse goes on
/// and is released.
Future<void> _expectOver(
  WidgetTester tester,
  ProviderContainer container,
  BlockInHand hand,
) async {
  expect(agendaDragOf(tester), isNull);
  expect(container.read(windowCursorProvider), isNull);
  await hand.bringBy(const Offset(90, 90));
  expect(agendaDragOf(tester), isNull);
  await hand.release();
  await settleLayer(tester);
  expect(agendaDragOf(tester), isNull);
  expect(formBox, findsNothing);
  final tasks = container.read(tasksRepositoryProvider);
  expect((tasks as WatchedTasksRepository).saved, isEmpty);
}

void main() {
  for (final (name, end) in [
    ('Esc', _pressEscape),
    ('the right button', (WidgetTester _, BlockInHand h) => h.pressRight()),
    (
      'another window that takes the focus',
      (WidgetTester tester, BlockInHand _) => loseWindow(tester),
    ),
  ]) {
    testWidgets('$name takes the block back to its place, selected, and saves '
        'nothing', (tester) async {
      final (container, hand) = await _pumpOnTheWay(tester);

      await end(tester, hand);

      expect(tester.getRect(agendaBlock('noon')).top, lessThan(hand.start.dy));
      expect(container.read(selectedTaskProvider), 'noon');
      await _expectOver(tester, container, hand);
    }, variant: onWindows);
  }

  testWidgets('so does a mouse that the system takes away', (tester) async {
    final (container, hand) = await _pumpOnTheWay(tester);

    await hand.loseMouse();
    await settleLayer(tester);

    expect(agendaDragOf(tester), isNull);
    expect(container.read(windowCursorProvider), isNull);
    final tasks = container.read(tasksRepositoryProvider);
    expect((tasks as WatchedTasksRepository).saved, isEmpty);
  }, variant: onWindows);

  for (final (name, end) in [
    ('dropped', (BlockInHand hand) => hand.drop()),
    ('let go', (BlockInHand hand) => hand.loseMouse()),
  ]) {
    testWidgets('once the block is $name, Esc lets the selection and the focus '
        'go, as before the drag', (tester) async {
      final (container, hand) = await _pumpOnTheWay(tester);
      await end(hand);
      expect(agendaDragOf(tester), isNull);
      expect(container.read(selectedTaskProvider), 'noon');

      await _pressEscape(tester, hand);

      expect(container.read(selectedTaskProvider), isNull);
      expect(hasFocus(tester, agendaBlock('noon')), isFalse);
    }, variant: onWindows);
  }

  testWidgets('when another week opens the drag is over, and nothing is '
      'saved', (tester) async {
    final (container, hand) = await _pumpOnTheWay(tester);

    await openInAgenda(tester, Day(2026, 12, 31));

    expect(agendaBlock('noon'), findsNothing);
    await _expectOver(tester, container, hand);
  }, variant: onWindows);

  testWidgets('when the agenda leaves the screen the drag is over, and nothing '
      'is saved', (tester) async {
    final (container, hand) = await _pumpOnTheWay(tester);

    (container.read(viewProvider.notifier) as _LeavingView).leave();
    await tester.pump();
    await waitForDatabase(tester);

    expect(agendaPane, findsNothing);
    await _expectOver(tester, container, hand);
    // The keys are for everybody again.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  }, variant: onWindows);
}
