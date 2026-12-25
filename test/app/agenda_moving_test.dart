import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/clock/now_provider.dart';

import '../support/clock/running_clock.dart';
import '../support/input/turn_wheel.dart';
import '../support/oracle/measured_moment.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/tasks/agenda_tasks.dart';

const Duration _frame = Duration(milliseconds: 16);

/// Shows the agenda in the smallest window, with a block from 12:00 to 14:00,
/// scrolled by the wheel until 40 px of it are behind the header.
///
/// Gives the clock of the app.
Future<DateTime Function()> _pumpHalfBehind(WidgetTester tester) async {
  final readNow = runningClock(tester);
  await pumpAgendaDay(
    tester,
    tasks: [timedTask('noon', start: 12, end: 14)],
    physicalSize: const Size(980, 640),
    readNow: readNow,
  );
  final sight = agendaSight(tester);
  final behind = tester.getRect(agendaBlock('noon')).top + 40 - sight.top;
  await turnWheel(tester, sight.center, Offset(0, behind));
  expect(tester.getRect(agendaBlock('noon')).top, sight.top - 40);
  return readNow;
}

/// Lets the time go until [left] before the first minute turns.
Future<void> _waitForMinute(
  WidgetTester tester,
  DateTime Function() readNow, {
  required Duration left,
}) {
  final gone = readNow().difference(measuredMoment);
  return tester.pump(const Duration(minutes: 1) - gone - left);
}

int _minute(WidgetTester tester) => tester.container().read(nowProvider).minute;

void main() {
  testWidgets('two fingers go on scrolling when the minute turns under them', (
    tester,
  ) async {
    const step = 4.3;
    const steps = 19;
    const turn = steps ~/ 2;
    final readNow = await _pumpHalfBehind(tester);
    await _waitForMinute(tester, readNow, left: _frame * turn);
    final minute = _minute(tester);
    final place = agendaSight(tester).center;
    final fingers = await tester.createGesture(
      kind: PointerDeviceKind.trackpad,
    );

    await fingers.panZoomStart(place);
    var last = agendaScroll(tester).pixels;
    for (var count = 1; count <= steps; count++) {
      await fingers.panZoomUpdate(place, pan: Offset(0, step * count));
      await tester.pump(_frame);
      final pixels = agendaScroll(tester).pixels;
      // The first ones only tell that it is a scroll.
      if (count > turn) {
        expect(pixels, closeTo(last - step, 0.01), reason: 'step $count');
      }
      last = pixels;
    }
    await fingers.panZoomEnd();
    await tester.pumpAndSettle();

    expect(_minute(tester), minute + 1);
    // It stops on a whole pixel.
    expect(last, isNot(last.round()));
    expect(agendaScroll(tester).pixels, last.round());
  }, variant: onWindows);

  testWidgets('a block that is on its way to be seen whole gets there when the '
      'minute turns', (tester) async {
    final readNow = await _pumpHalfBehind(tester);
    await _waitForMinute(tester, readNow, left: _frame * 6);
    final minute = _minute(tester);
    final block = agendaBlock('noon');
    final top = agendaSight(tester).top;

    await tester.tapAt(Offset(tester.getCenter(block).dx, top + 20));
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(_frame);
    }

    expect(_minute(tester), minute + 1);
    // Below the header, with the room of the ring.
    expect(tester.getRect(block).top, top + 2);
  }, variant: onWindows);

  testWidgets('what is on its way gets there when a task of another day is '
      'saved', (tester) async {
    await _pumpHalfBehind(tester);
    final scroll = agendaScroll(tester);
    final destination = scroll.pixels - 97;
    unawaited(
      scroll.animateTo(
        destination,
        duration: const Duration(milliseconds: 200),
        curve: Curves.ease,
      ),
    );
    await tester.pump();
    await tester.pump(_frame * 4);

    await tester
        .container()
        .read(tasksRepositoryProvider)
        .add(timedTask('new', start: 9, end: 10, day: Day(2026, 12, 22)));
    await waitForDatabase(tester);
    expect(agendaBlock('new'), findsOneWidget);
    expect(scroll.pixels, isNot(destination));
    await tester.pumpAndSettle();

    expect(scroll.pixels, destination);
  }, variant: onWindows);
}
