import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../support/drag/block_in_hand.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/routines/sample_part.dart';
import '../support/routines/water_category.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

final Day _today = sampleTask().day;
final Day _friday = Day(2026, 12, 25);

void main() {
  testWidgets('it takes the whole width of the day under the mouse, and goes '
      'back to the first one when the mouse does', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('party', start: 16, end: 18, day: _friday),
        timedTask('lunch', start: 16, end: 18, day: _friday),
      ],
    );
    final before = tester.getRect(agendaBlock('party'));
    final other = tester.getRect(agendaBlock('lunch'));
    final hand = await BlockInHand.take(tester, 'party');
    final day = tester.getRect(agendaDay(_friday));
    final whole = tester.getRect(agendaBlock('party'));
    // They shared the day until now. 2 px on each side, and the line.
    expect(before.width, lessThan(day.width / 2));
    expect(whole.width, closeTo(day.width - 5, 1));
    expect(whole.top, before.top);

    await hand.bringToDay(_today);
    expect(agendaTargetOf(tester), '2026-12-24 16:00-18:00');
    final column = tester.getRect(agendaDay(_today));
    final moved = tester.getRect(agendaBlock('party'));
    expect(moved.left, closeTo(column.left + 3, 1));
    expect(moved.width, closeTo(column.width - 5, 1));
    expect(moved.top, before.top);
    expect(tester.getRect(agendaBlock('lunch')), other);

    await hand.bringToDay(_friday);
    expect(agendaTargetOf(tester), '2026-12-25 16:00-18:00');
    expect(tester.getRect(agendaBlock('party')), whole);
    await hand.drop();
  }, variant: onWindows);

  testWidgets('it jumps a quarter of an hour at a time, held by the same '
      'point', (tester) async {
    await pumpAgendaDay(tester, tasks: [timedTask('noon', start: 12, end: 14)]);
    final before = tester.getRect(agendaBlock('noon'));
    final hand = await BlockInHand.take(
      tester,
      'noon',
      // Above the grip, at the foot.
      press: before.bottomCenter - const Offset(0, 9),
    );
    expect(agendaTargetOf(tester), '2026-12-24 12:00-14:00');

    for (final (down, target, jumped) in [
      (5.0, '12:00-14:00', 0),
      (6.0, '12:15-14:15', 1),
      (16.0, '12:15-14:15', 1),
      (17.0, '12:30-14:30', 2),
      (-17.0, '11:30-13:30', -2),
    ]) {
      await hand.bringBy(Offset(0, down));

      expect(agendaTargetOf(tester), '2026-12-24 $target', reason: '$down');
      expect(
        tester.getRect(agendaBlock('noon')),
        before.translate(0, jumped * quarterHeight),
      );
    }
    await hand.drop();
  }, variant: onWindows);

  testWidgets('beside the seven days it stays in the last one that it had', (
    tester,
  ) async {
    await pumpAgendaDay(tester, tasks: [timedTask('noon', start: 12, end: 14)]);
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringToDay(_friday);

    await hand.bringMouseTo(Offset(40, hand.start.dy + 2 * quarterHeight));
    expect(agendaTargetOf(tester), '2026-12-25 12:30-14:30');
    await hand.bringMouseTo(Offset(1919, hand.start.dy));
    expect(agendaTargetOf(tester), '2026-12-25 12:00-14:00');
    await hand.drop();
  }, variant: onWindows);

  testWidgets('it does not start before the first hour of the agenda', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
      physicalSize: const Size(980, 640),
    );
    final sight = agendaSight(tester);
    final twelve = tester.getRect(agendaHour(12)).top - sight.top;
    await turnWheel(tester, sight.center, Offset(0, twelve));
    expect(tester.getRect(agendaHour(12)).top, sight.top);
    final hand = await BlockInHand.take(
      tester,
      'noon',
      press: tester.getCenter(agendaBlock('noon')),
    );

    // Above the window, and long before what is in sight.
    await hand.bringMouseTo(Offset(hand.start.dx, -2000));

    expect(agendaTargetOf(tester), '2026-12-24 06:00-08:00');
    await hand.loseMouse();
  }, variant: onWindows);

  testWidgets('one of 90 minutes stops with its whole length in the day', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        timedTask(
          'noon',
          start: 12,
          end: 14,
        ).copyWith(endTime: ClockTime(13, 30)),
      ],
    );
    final hand = await BlockInHand.take(tester, 'noon');

    await hand.bringBy(const Offset(0, 47 * quarterHeight));

    expect(agendaTargetOf(tester), '2026-12-24 22:30-23:59');
    await hand.drop();
  }, variant: onWindows);

  testWidgets('one of a routine changes its hours, and not its day', (
    tester,
  ) async {
    await pumpDay(
      tester,
      parts: [
        samplePart(startTime: ClockTime(12, 0), endTime: ClockTime(14, 0)),
      ],
      categories: [waterCategory],
      overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
    );
    final id = occurrenceId((routineId: 'r1', day: _today));
    final hand = await BlockInHand.take(tester, id);

    await hand.bringToDay(_friday, down: 4 * quarterHeight);

    expect(agendaTargetOf(tester), '2026-12-24 13:00-15:00');
    await hand.drop();
    expect(
      tester.getRect(agendaBlock(id)).top,
      greaterThan(
        tester
            .getRect(agendaBlock(occurrenceId((routineId: 'r1', day: _friday))))
            .top,
      ),
    );
  }, variant: onWindows);
}
