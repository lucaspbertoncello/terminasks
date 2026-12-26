import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/focus_task.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/motion/flying_cards.dart';
import '../support/motion/moving_card.dart';
import '../support/motion/trip_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/pump/pump_until_done.dart';
import '../support/pump/pump_view_switcher.dart';

/// Shows the board with `t1` in the air.
Future<ProviderContainer> _pumpInTheAir(WidgetTester tester) async {
  final container = await pumpTwoTasks(tester);
  await _sendToTheAir(tester);
  return container;
}

/// Completes `t1` with `x`, and waits until its copy is in the air.
Future<void> _sendToTheAir(WidgetTester tester) async {
  await focusTask(tester, 't1');
  await pressCharacter(tester, 'x');
  await waitForDatabase(tester);
  await tester.pump(const Duration(milliseconds: 100));
  expect(flyingCopy('t1'), findsOneWidget);
}

void _expectNothingOnItsWay(ProviderContainer container) {
  expect(container.selected, isNull);
  expect(isWithFrame(), isTrue);
  expect(container.read(taskTripsProvider), isEmpty);
  expect(container.read(cardFlightsProvider), isEmpty);
}

/// Goes back to the board, and expects `t1` to be seen in its new column.
Future<void> _expectDoneOnBoard(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await clickOn(tester, viewOption(AppView.board));
  await waitForDatabase(tester);
  await tester.pump(wholeFlight);

  expect(container.read(viewProvider), AppView.board);
  expect(
    find.descendant(of: columnOf(TaskStatus.done), matching: cardPart('t1')),
    findsOneWidget,
  );
  expectAllLanded(tester, container);
  expect(container.selected, isNull);
}

void main() {
  for (final (key, pane) in [('v', agendaPane), ('V', heatmapBox)]) {
    testWidgets('$key with a card in the air ends its flight at once, with '
        'nothing selected, and the card is in its column when the board is '
        'back', (tester) async {
      final container = await _pumpInTheAir(tester);

      await pressCharacter(tester, key);
      await tester.pump();

      expect(flyingCopy('t1'), findsNothing);
      expect(pane, findsOneWidget);
      _expectNothingOnItsWay(container);
      await tester.pump(wholeFlight);
      _expectNothingOnItsWay(container);
      await _expectDoneOnBoard(tester, container);
    }, variant: onWindows);
  }

  testWidgets('a card that would land in the very frame of the change selects '
      'nothing', (tester) async {
    final container = await _pumpInTheAir(tester);

    await pressCharacter(tester, 'v');
    await tester.pump(wholeFlight);

    expect(agendaPane, findsOneWidget);
    _expectNothingOnItsWay(container);
    await tester.pump();
    _expectNothingOnItsWay(container);
    await _expectDoneOnBoard(tester, container);
  }, variant: onWindows);

  testWidgets('v and V before a frame leave the board there, with the card in '
      'its column', (tester) async {
    final container = await _pumpInTheAir(tester);

    await pressCharacter(tester, 'v');
    await pressCharacter(tester, 'V');
    await tester.pump();

    expect(container.read(viewProvider), AppView.board);
    _expectNothingOnItsWay(container);
    expectAllLanded(tester, container);
    await tester.pump(wholeFlight);
    _expectNothingOnItsWay(container);
  }, variant: onWindows);

  testWidgets('x and v while another write holds the queue complete the task '
      'with no trip', (tester) async {
    final container = await pumpTwoTasks(tester);
    final trips = <Set<String>>[];
    container.listen(
      taskTripsProvider,
      (_, trip) => trips.add(trip.keys.toSet()),
    );
    final ahead = Completer<void>();
    unawaited(container.read(writeQueueProvider).run(() => ahead.future));
    await focusTask(tester, 't1');

    await pressCharacter(tester, 'x');
    await pressCharacter(tester, 'v');
    await waitForDatabase(tester);
    expect(agendaPane, findsOneWidget);
    ahead.complete();
    await waitForDatabase(tester);

    final task = await pumpUntilDone(
      tester,
      () => container.read(tasksRepositoryProvider).find('t1'),
    );
    expect(task?.status, TaskStatus.done);
    expect(trips, isEmpty);
    _expectNothingOnItsWay(container);
    await _expectDoneOnBoard(tester, container);
  }, variant: onWindows);

  testWidgets('the board that came back moves its cards as before: x makes one '
      'fly, and the one below it slides up', (tester) async {
    final container = await pumpTwoTasks(tester);
    await pressCharacter(tester, 'v');
    await tester.pump();
    expect(agendaPane, findsOneWidget);
    await pressCharacter(tester, 'V');
    await waitForDatabase(tester);
    await tester.pump(wholeFlight);
    final before = topOf(tester, 't2');
    expect(before, slotOf(tester, 't2').top);

    await _sendToTheAir(tester);

    final room = slotOf(tester, 't2').top;
    expect(room, lessThan(before));
    expect(topOf(tester, 't2'), allOf(greaterThan(room), lessThan(before)));
    await tester.pump(wholeFlight);
    expectLanded(tester, container);
  }, variant: onWindows);
}
