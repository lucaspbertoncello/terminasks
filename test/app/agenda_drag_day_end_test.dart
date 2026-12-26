import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';

import '../support/clock/running_clock.dart';
import '../support/drag/block_in_hand.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

final Finder _hours = find.byKey(const ValueKey('hours'));

/// Shows a block of a quarter of an hour, at 21:00, in a window where the hours
/// of [hourHeight] do not fit, scrolled to its end.
Future<void> _pumpShort(WidgetTester tester, double hourHeight) async {
  await pumpAgendaDay(
    tester,
    tasks: [
      timedTask(
        'short',
        start: 21,
        end: 22,
      ).copyWith(endTime: ClockTime(21, 15)),
    ],
    physicalSize: const Size(1920, 640),
    readNow: runningClock(tester),
    overrides: [
      initialAgendaSizeProvider.overrideWithValue(
        AgendaSize.standard.withHourHeight(hourHeight),
      ),
    ],
  );
  await turnWheel(tester, agendaSight(tester).center, const Offset(0, 2000));
  expect(tester.getRect(_hours).bottom, agendaSight(tester).bottom);
}

/// Takes the block to the foot of what is seen, and lets the edge scroll.
Future<BlockInHand> _takeToEnd(WidgetTester tester) async {
  final hand = await BlockInHand.take(tester, 'short');
  final foot = agendaSight(tester).bottom - 1;
  await hand.bringMouseTo(Offset(hand.start.dx, foot));
  for (var frame = 0; frame < 30; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(agendaTargetOf(tester), '2026-12-24 23:45-23:59');
  return hand;
}

/// Expects the block to be whole at the end of what scrolls.
void _expectWhole(WidgetTester tester) {
  final block = tester.getRect(agendaBlock('short'));
  expect(block.height, 19);
  expect(block.bottom, agendaSight(tester).bottom);
}

void main() {
  for (final hourHeight in [32.0, 44.0]) {
    testWidgets('with hours of $hourHeight px, a short block in the hand is '
        'whole at the end of the day, and stays where it is once dropped', (
      tester,
    ) async {
      await _pumpShort(tester, hourHeight);
      final end = agendaScroll(tester).pixels;

      final hand = await _takeToEnd(tester);
      _expectWhole(tester);
      final place = agendaScroll(tester).pixels;
      expect(place, greaterThan(end));

      // The line of now goes on, and what scrolls stays.
      await tester.pump(const Duration(minutes: 1));
      expect(agendaScroll(tester).pixels, place);

      await hand.release();
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(Duration.zero);
        _expectWhole(tester);
        expect(agendaScroll(tester).pixels, place);
      }
      await hand.drop();
      expect(agendaDragOf(tester), isNull);
      _expectWhole(tester);
    }, variant: onWindows);
  }

  testWidgets('taken from the end of the day, what scrolls ends with the hours '
      'again', (tester) async {
    await _pumpShort(tester, 44);
    final end = agendaScroll(tester).pixels;
    final hand = await _takeToEnd(tester);

    await hand.bringMouseTo(agendaSight(tester).center);

    expect(agendaScroll(tester).pixels, end);
    expect(tester.getRect(_hours).bottom, agendaSight(tester).bottom);
    await hand.loseMouse();
  }, variant: onWindows);

  testWidgets('given up at the end of the day, so it does', (tester) async {
    await _pumpShort(tester, 44);
    final end = agendaScroll(tester).pixels;
    final hand = await _takeToEnd(tester);

    await hand.loseMouse();

    expect(agendaDragOf(tester), isNull);
    expect(agendaScroll(tester).pixels, end);
  }, variant: onWindows);
}
