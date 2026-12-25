import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../support/clock/running_clock.dart';
import '../support/input/click_on.dart';
import '../support/input/scroll_with_two_fingers.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/tasks/agenda_tasks.dart';

const Size _smallest = Size(980, 640);
const Duration _minute = Duration(minutes: 1);

/// 07:30 in a window that has where to scroll.
const double _opening = 66;

/// The end of the hours, without strips, at 1920 × 1080.
const double _end = 86;

final Day _nextThursday = Day(2026, 12, 31);
final Task _noon = timedTask('noon', start: 12, end: 13);

Future<void> _turn(WidgetTester tester, double by) {
  return turnWheel(tester, agendaSight(tester).center, Offset(0, by));
}

void main() {
  testWidgets('with a strip it opens at the start, and the next week, without '
      'one, at 07:30, as long as nobody touches it', (tester) async {
    await pumpAgendaDay(tester, tasks: twoStrips());
    expect(agendaScroll(tester).pixels, 0);

    await openInAgenda(tester, _nextThursday);

    expect(agendaScroll(tester).pixels, _opening);
  }, variant: onWindows);

  testWidgets('without where to go it opens at the end, and a minute later is '
      'there in every frame', (tester) async {
    await pumpAgendaDay(tester, tasks: [_noon], readNow: runningClock(tester));
    expect(agendaScroll(tester).pixels, _end);

    await tester.pump(_minute);
    for (var frame = 0; frame < 30; frame++) {
      expect(agendaScroll(tester).pixels, _end);
      await tester.pump(const Duration(milliseconds: 16));
    }
  }, variant: onWindows);

  testWidgets('as long as nobody touches it, it goes with the clock', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      tasks: [_noon],
      physicalSize: _smallest,
      readNow: runningClock(tester),
    );
    // 12:06, two hours and a half before now.
    expect(agendaScroll(tester).pixels, 268);

    await tester.pump(const Duration(minutes: 15));

    expect(agendaScroll(tester).pixels, 279);
  }, variant: onWindows);

  for (final (name, change) in <(String, Future<void> Function(WidgetTester))>[
    (
      'another day of the week',
      (tester) async => tester
          .container()
          .read(openDayProvider.notifier)
          .open(Day(2026, 12, 25)),
    ),
    (
      'a write',
      (tester) => tester.container().read(taskActionsProvider).toggle('noon'),
    ),
  ]) {
    testWidgets('$name takes it back there too', (tester) async {
      await pumpAgendaDay(tester, tasks: [_noon], physicalSize: _smallest);
      agendaScroll(tester).jumpTo(100);

      unawaited(change(tester));
      await waitForDatabase(tester);

      expect(agendaScroll(tester).pixels, 268);
    }, variant: onWindows);
  }

  for (final (name, touch) in [
    ('the wheel', (WidgetTester tester) => _turn(tester, 60)),
    (
      'two fingers on the touchpad',
      (WidgetTester tester) =>
          scrollWithTwoFingers(tester, agendaSight(tester).center),
    ),
    (
      'a press',
      (WidgetTester tester) =>
          clickOn(tester, find.byKey(const ValueKey('hours'))),
    ),
  ]) {
    testWidgets('touched by $name, it stays, a minute later and in another '
        'week', (tester) async {
      await pumpAgendaDay(
        tester,
        tasks: [_noon],
        physicalSize: _smallest,
        readNow: runningClock(tester),
      );

      await touch(tester);
      await tester.pumpAndSettle();
      final left = agendaScroll(tester).pixels;
      await tester.pump(const Duration(minutes: 15));
      expect(agendaScroll(tester).pixels, left);

      await openInAgenda(tester, _nextThursday);
      expect(agendaScroll(tester).pixels, left);
      await openInAgenda(tester, Day(2026, 12, 28));
      expect(agendaScroll(tester).pixels, left);
    }, variant: onWindows);
  }
}
