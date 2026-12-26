import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/drag/block_in_hand.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

const Duration _tenth = Duration(milliseconds: 100);

/// Shows a block from 12:00 to 14:00 in the smallest window, with 12:00 at
/// [down] pixels below the header.
Future<Rect> _pumpNoon(WidgetTester tester, {required double down}) async {
  await pumpAgendaDay(
    tester,
    tasks: [timedTask('noon', start: 12, end: 14)],
    physicalSize: const Size(980, 640),
  );
  final sight = agendaSight(tester);
  final block = tester.getRect(agendaBlock('noon'));
  await turnWheel(
    tester,
    sight.center,
    Offset(0, block.top - sight.top - down),
  );
  expect(tester.getRect(agendaBlock('noon')).top, sight.top + down);
  return sight;
}

void main() {
  testWidgets('less than 36 px from the foot it scrolls at 540 px each second, '
      'with the mouse still, and the block goes along', (tester) async {
    final sight = await _pumpNoon(tester, down: 150);
    final hand = await BlockInHand.take(tester, 'noon');
    final before = agendaScroll(tester).pixels;

    await hand.bringMouseTo(Offset(hand.start.dx, sight.bottom - 37));
    await tester.pump(_tenth);
    expect(agendaScroll(tester).pixels, before);
    final target = agendaDragOf(tester)!.times.start!.minuteOfDay;

    await hand.bringMouseTo(Offset(hand.start.dx, sight.bottom - 35));
    await tester.pump(_tenth);
    expect(agendaScroll(tester).pixels, before + 54);
    final top = tester.getRect(agendaBlock('noon')).top;
    await tester.pump(_tenth);
    expect(agendaScroll(tester).pixels, before + 108);

    // 108 px of 44 each hour.
    final later = agendaDragOf(tester)!.times.start!.minuteOfDay;
    expect(later - target, closeTo(147, 15));
    expect(
      tester.getRect(agendaBlock('noon')).top,
      closeTo(top, quarterHeight),
    );

    await hand.bringMouseTo(sight.center);
    final rest = agendaScroll(tester).pixels;
    await tester.pump(_tenth);
    expect(agendaScroll(tester).pixels, rest);
    await hand.loseMouse();
  }, variant: onWindows);

  testWidgets('less than 90 px from the top, with the header in them, it '
      'scrolls back, up to the start', (tester) async {
    final sight = await _pumpNoon(tester, down: 150);
    final top = sight.top - agendaHeader;
    final hand = await BlockInHand.take(tester, 'noon');
    final before = agendaScroll(tester).pixels;
    expect(before, greaterThan(60));

    await hand.bringMouseTo(Offset(hand.start.dx, top + 91));
    await tester.pump(_tenth);
    expect(agendaScroll(tester).pixels, before);

    await hand.bringMouseTo(Offset(hand.start.dx, top + 89));
    await tester.pump(_tenth);
    expect(agendaScroll(tester).pixels, before - 54);
    await tester.pump(const Duration(seconds: 2));
    expect(agendaScroll(tester).pixels, 0);
    await hand.loseMouse();
  }, variant: onWindows);

  testWidgets('once dropped it does not scroll any more', (tester) async {
    final sight = await _pumpNoon(tester, down: 150);
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringMouseTo(Offset(hand.start.dx, sight.bottom - 5));
    await tester.pump(_tenth);
    expect(agendaDragOf(tester), isNotNull);
    final place = agendaScroll(tester).pixels;

    await hand.drop();
    await tester.pump(_tenth);
    await tester.pump(_tenth);

    expect(agendaDragOf(tester), isNull);
    expect(agendaScroll(tester).pixels, place);
  }, variant: onWindows);

  testWidgets('the wheel still scrolls, and the block follows what comes under '
      'the mouse', (tester) async {
    final sight = await _pumpNoon(tester, down: 150);
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringMouseTo(Offset(hand.start.dx, sight.center.dy));
    final top = tester.getRect(agendaBlock('noon')).top;
    final start = agendaDragOf(tester)!.times.start!.minuteOfDay;

    await turnWheel(tester, sight.center, const Offset(0, 88));

    expect(agendaDragOf(tester)!.times.start!.minuteOfDay, start + 120);
    expect(tester.getRect(agendaBlock('noon')).top, top);
    await hand.loseMouse();
  }, variant: onWindows);
}
