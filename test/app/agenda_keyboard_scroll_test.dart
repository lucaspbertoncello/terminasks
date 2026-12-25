import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/ringed_item.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

const Size _window = Size(1536, 824);
const Size _smallest = Size(980, 640);
const Curve _follow = Cubic(0.2, 0.8, 0.2, 1);

final Day _friday = Day(2026, 12, 25);

void main() {
  testWidgets('down and up a day that does not fit, each block is whole in '
      'sight, with its ring', (tester) async {
    final hours = [for (var hour = 7; hour <= 21; hour += 2) hour];
    final container = await pumpAgendaDay(
      tester,
      tasks: [
        for (final hour in hours)
          timedTask('at$hour', start: hour, end: hour + 1),
      ],
      physicalSize: _window,
    );

    for (final (key, hour) in [
      ('j', hours.first),
      ('G', hours.last),
      for (final hour in hours.reversed.skip(1)) ('k', hour),
    ]) {
      await pressCharacter(tester, key);
      final block = agendaBlock('at$hour');
      expect(await isRinged(tester, block), isTrue, reason: '$key, $hour');
      expect(container.read(selectedTaskProvider), 'at$hour');
      expectWholeInSight(tester, block);
    }
  }, variant: onWindows);

  testWidgets('of a block that does not fit, the start is what is seen', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('night', start: 21, end: 22),
        timedTask('long', start: 8, end: 23, day: _friday),
      ],
      physicalSize: _window,
    );
    await pressCharacter(tester, 'j');
    await tester.pump(const Duration(seconds: 1));

    await pressCharacter(tester, 'l');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final sight = agendaSight(tester);
    final Rect(:top, :bottom) = tester.getRect(agendaBlock('long'));
    expect(top, sight.top + 2);
    expect(bottom, greaterThan(sight.bottom));
  }, variant: onWindows);

  testWidgets('the agenda goes to the block in 200 ms', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('morning', start: 7, end: 8),
        timedTask('night', start: 21, end: 22),
      ],
      physicalSize: _smallest,
    );
    await pressCharacter(tester, 'j');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final start = agendaScroll(tester).pixels;

    await pressCharacter(tester, 'G');
    await tester.pump();
    expect(agendaScroll(tester).pixels, start);
    await tester.pump(const Duration(milliseconds: 100));
    final halfway = agendaScroll(tester).pixels - start;
    await tester.pump(const Duration(milliseconds: 90));
    final almost = agendaScroll(tester).pixels - start;
    await tester.pump(const Duration(milliseconds: 10));
    final whole = agendaScroll(tester).pixels - start;

    expect(almost, lessThan(whole));
    expect(halfway, closeTo(whole * _follow.transform(0.5), 0.01));
    expectWholeInSight(tester, agendaBlock('night'));
  }, variant: onWindows);
}
