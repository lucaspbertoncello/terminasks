import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/selection/arriving_card_provider.dart';

import '../../support/clock/running_clock.dart';
import '../../support/fakes/slow_tasks_repository.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/press_character.dart';
import '../../support/motion/last_minute.dart';
import '../../support/motion/trip_scene.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/tasks/agenda_tasks.dart';

// Low: only some of the hours are in sight at once.
const Size _window = Size(1920, 640);

/// Shows the agenda, where the new task is called `new`.
Future<ProviderContainer> _pump(
  WidgetTester tester, {
  List<Task> tasks = const [],
  Day? openDay,
  List<Override> overrides = const [],
}) {
  return pumpAgendaDay(
    tester,
    tasks: tasks,
    openDay: openDay,
    readNow: runningClock(tester),
    physicalSize: _window,
    overrides: [newIdProvider.overrideWithValue(() => 'new'), ...overrides],
  );
}

void main() {
  testWidgets('the new block gets the focus and is seen whole, and the minutes '
      'that pass do not take it away', (tester) async {
    final container = await _pump(tester);
    final opening = agendaScroll(tester).pixels;

    await runCommand(tester, 'nova Jantar @21');

    expect(find.text('criada: Jantar'), findsOne);
    expect(container.selected, 'new');
    expect(hasFocus(tester, agendaBlock('new')), isTrue);
    expect(agendaScroll(tester).pixels, greaterThan(opening));
    expectWholeInSight(tester, agendaBlock('new'));

    await tester.pump(const Duration(minutes: 1));
    await settleLayer(tester);
    expectWholeInSight(tester, agendaBlock('new'));
  }, variant: onWindows);

  testWidgets('with a block with the focus, the new one takes it, in any day '
      'of the week that is open', (tester) async {
    final monday = Day(2026, 12, 28);
    final container = await _pump(
      tester,
      tasks: [timedTask('early', start: 7, end: 8, day: monday)],
      openDay: monday,
    );
    await pressCharacter(tester, 'j');
    await settleLayer(tester);
    expect(hasFocus(tester, agendaBlock('early')), isTrue);

    await runCommand(tester, 'nova Jantar @21');

    expect(container.selected, 'new');
    expect(hasFocus(tester, agendaBlock('new')), isTrue);
    expectWholeInSight(tester, agendaBlock('new'));
  }, variant: onWindows);

  for (final (name, day) in [
    ('this week', Day(2026, 12, 22)),
    ('a week that is over', Day(2026, 12, 15)),
  ]) {
    testWidgets('on a day that is gone, of $name, the block is where it was '
        'due and gets the focus', (tester) async {
      final container = await _pump(tester, openDay: day);

      await runCommand(tester, 'nova Jantar @21');

      expect(find.text('criada: Jantar'), findsOne);
      expect(container.toasts, ['tarefa marcada para qui, 24 de dezembro']);
      expect(container.selected, 'new');
      expect(hasFocus(tester, agendaBlock('new')), isTrue);
      expectWholeInSight(tester, agendaBlock('new'));
      await letNoticesLeave(tester);
    }, variant: onWindows);
  }

  testWidgets('without hours, on a day that is gone of this week, it is in the '
      'strip of today and gets the focus', (tester) async {
    final container = await _pump(tester, openDay: Day(2026, 12, 22));

    await runCommand(tester, 'nova Jantar');

    expect(find.text('criada: Jantar'), findsOne);
    expect(container.selected, 'new');
    expect(hasFocus(tester, agendaChip('new')), isTrue);
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('without hours, in a week that is over, which does not show it, '
      'it is told and nothing is left selected', (tester) async {
    final day = Day(2026, 12, 15);
    final container = await _pump(
      tester,
      tasks: [lateTask('early', from: day)],
      openDay: day,
    );
    await pressCharacter(tester, 'j');
    await settleLayer(tester);
    expect(hasFocus(tester, agendaBlock('early')), isTrue);

    await runCommand(tester, 'nova Jantar');

    expect(find.text('criada: Jantar'), findsOne);
    expect(container.toasts, ['tarefa marcada para qui, 24 de dezembro']);
    expect(container.selected, isNull);
    expect(container.read(arrivingCardProvider), isNull);
    expect(hasFocus(tester, agendaBlock('early')), isFalse);
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('a layer that opens before the block arrives keeps the focus, '
      'and the agenda stays where it is', (tester) async {
    final delay = ReadingDelay();
    final container = await _pump(
      tester,
      overrides: [slowTasksRepository(delay)],
    );
    final opening = agendaScroll(tester).pixels;
    delay.time = const Duration(seconds: 4);
    await writeCommand(tester, 'nova Jantar @21');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await waitForDatabase(tester);
    expect(container.read(arrivingCardProvider), 'new');

    await pressCharacter(tester, 'n');
    await tester.pump(const Duration(seconds: 5));
    await settleLayer(tester);

    expect(agendaBlock('new'), findsOne);
    expect(container.selected, 'new');
    expect(hasFocus(tester, formBox), isTrue);
    expect(agendaScroll(tester).pixels, closeTo(opening, 5));
  }, variant: onWindows);
}
