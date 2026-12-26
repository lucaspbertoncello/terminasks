import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../support/drag/block_in_hand.dart';
import '../support/input/cursor_of_mouse.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

void main() {
  testWidgets('by the grip the end follows the mouse, and neither the start '
      'nor the day changes', (tester) async {
    await pumpAgendaDay(tester, tasks: [timedTask('noon', start: 12, end: 14)]);
    final before = tester.getRect(agendaBlock('noon'));
    final hand = await BlockInHand.stretch(tester, 'noon');
    expect(agendaDragOf(tester)?.isStretching, isTrue);
    expect(agendaTargetOf(tester), '2026-12-24 12:00-14:00');

    await hand.bringBy(const Offset(0, 4 * quarterHeight));
    expect(agendaTargetOf(tester), '2026-12-24 12:00-15:00');
    final longer = tester.getRect(agendaBlock('noon'));
    expect(longer.topLeft, before.topLeft);
    expect(longer.height, before.height + 44);

    await hand.bringToDay(Day(2026, 12, 22), down: 2 * quarterHeight);
    expect(agendaTargetOf(tester), '2026-12-24 12:00-14:30');

    await hand.bringBy(const Offset(0, -300));
    expect(agendaTargetOf(tester), '2026-12-24 12:00-12:15');
    await hand.drop();
  }, variant: onWindows);

  testWidgets('it stops with the day, and one from 08:00 is still a block', (
    tester,
  ) async {
    await pumpAgendaDay(tester, tasks: [timedTask('all', start: 8, end: 14)]);
    final hand = await BlockInHand.stretch(tester, 'all');

    await hand.bringMouseTo(Offset(hand.start.dx, 5000));
    await tester.pump(const Duration(seconds: 2));
    expect(agendaTargetOf(tester), '2026-12-24 08:00-23:59');
    await hand.drop();

    expect(agendaDragOf(tester), isNull);
    expect(agendaBlock('all'), findsOneWidget);
    expect(agendaChip('all'), findsNothing);
    expect(tester.getRect(agendaBlock('all')).height, closeTo(16 * 44 - 3, 2));
  }, variant: onWindows);

  testWidgets('the mouse is the one of the drag in the whole window, until the '
      'block is dropped', (tester) async {
    await pumpAgendaDay(tester, tasks: [timedTask('noon', start: 12, end: 14)]);
    const statusBar = Offset(900, 1075);
    final stretching = await BlockInHand.stretch(tester, 'noon');
    for (final place in [stretching.start, statusBar, const Offset(500, 10)]) {
      await stretching.bringMouseTo(place);
      expect(
        cursorOfMouse(),
        SystemMouseCursors.resizeUpDown,
        reason: '$place',
      );
    }
    await stretching.drop();
    await tester.pump();
    expect(cursorOfMouse(), isNot(SystemMouseCursors.resizeUpDown));

    final moving = await BlockInHand.take(tester, 'noon');
    for (final place in [moving.start, statusBar, const Offset(500, 10)]) {
      await moving.bringMouseTo(place);
      expect(cursorOfMouse(), SystemMouseCursors.grabbing, reason: '$place');
    }
    await moving.loseMouse();
  }, variant: onWindows);
}
