import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/selection/arriving_card_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

import '../../support/fakes/slow_tasks_repository.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/press_character.dart';
import '../../support/motion/trip_scene.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_until_done.dart';
import '../../support/tasks/tasks_in_a_row.dart';

const Duration _reading = Duration(seconds: 4);

/// Shows the app with `task0` and `task1`, where the task `new` was just created
/// by a command, and its card only comes after [_reading].
Future<ProviderContainer> _pumpWaiting(WidgetTester tester) async {
  final delay = ReadingDelay();
  final container = await pumpDay(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 2),
    overrides: [
      slowTasksRepository(delay),
      newIdProvider.overrideWithValue(() => 'new'),
    ],
  );
  delay.time = _reading;
  await writeCommand(tester, 'nova Ligar para o contador');
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await waitForDatabase(tester);
  expect(find.text('criada: Ligar para o contador'), findsOne);
  expect(cardPart('new'), findsNothing);
  expect(container.selected, 'new');
  expect(container.read(arrivingCardProvider), 'new');
  return container;
}

/// Lets every reading arrive, and what comes of it end.
Future<void> _letArrive(WidgetTester tester) async {
  for (var reading = 0; reading < 3; reading++) {
    await tester.pump(_reading);
    await settleLayer(tester);
  }
}

bool _isOnNew(WidgetTester tester) => hasFocus(tester, cardPart('new'));

void main() {
  testWidgets('the card gets the focus when it arrives, however late', (
    tester,
  ) async {
    final container = await _pumpWaiting(tester);

    await _letArrive(tester);

    expect(_isOnNew(tester), isTrue);
    expect(container.read(arrivingCardProvider), isNull);
  }, variant: onWindows);

  testWidgets('another day that opens first forgets the card, also when the '
      'day of before is back', (tester) async {
    final container = await _pumpWaiting(tester);

    container.open(Day(2026, 12, 25));
    await tester.pump();
    expect(container.read(arrivingCardProvider), isNull);
    container.open(today);
    await _letArrive(tester);

    expect(cardPart('new'), findsOne);
    expect(_isOnNew(tester), isFalse);
  }, variant: onWindows);

  testWidgets('another view that opens first forgets the card, also when the '
      'board is back', (tester) async {
    final container = await _pumpWaiting(tester);

    for (final view in [AppView.agenda, AppView.board]) {
      container.read(viewActionsProvider).show(view);
      await tester.pump();
      expect(container.read(arrivingCardProvider), isNull);
    }
    await _letArrive(tester);

    expect(cardPart('new'), findsOne);
    expect(_isOnNew(tester), isFalse);
  }, variant: onWindows);

  testWidgets('a layer that opens first keeps the focus, and the card is only '
      'selected', (tester) async {
    final container = await _pumpWaiting(tester);

    await pressCharacter(tester, 'n');
    expect(container.read(arrivingCardProvider), isNull);
    await _letArrive(tester);
    expect(hasFocus(tester, formBox), isTrue);

    layersOf(tester).finish();
    await settleLayer(tester);
    expect(cardPart('new'), findsOne);
    expect(container.selected, 'new');
    expect(_isOnNew(tester), isFalse);
  }, variant: onWindows);

  testWidgets('who is writing in the search goes on there, and the card is '
      'only selected', (tester) async {
    final container = await _pumpWaiting(tester);
    final search = container.read(searchFocusProvider)..requestFocus();

    await _letArrive(tester);

    expect(cardPart('new'), findsOne);
    expect(search.hasPrimaryFocus, isTrue);
    expect(container.selected, 'new');
    expect(container.read(arrivingCardProvider), isNull);
  }, variant: onWindows);

  testWidgets('a card that a new filter hides is not waited for, nor is it '
      'when the filter is gone', (tester) async {
    final container = await _pumpWaiting(tester);

    container.read(boardFilterProvider.notifier).search('plantas');
    await _letArrive(tester);
    expect(cardPart('new'), findsNothing);
    expect(container.read(arrivingCardProvider), isNull);

    container.read(boardFilterProvider.notifier).search('');
    await settleLayer(tester);
    expect(cardPart('new'), findsOne);
    expect(_isOnNew(tester), isFalse);
  }, variant: onWindows);

  testWidgets('a task that is deleted before its card arrives is not waited '
      'for', (tester) async {
    final container = await _pumpWaiting(tester);

    await pumpUntilDone(tester, () async {
      await container.read(taskActionsProvider).remove('new');
      return true;
    });
    await _letArrive(tester);

    expect(cardPart('new'), findsNothing);
    expect(container.read(arrivingCardProvider), isNull);
  }, variant: onWindows);
}
