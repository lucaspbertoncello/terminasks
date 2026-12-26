import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';

import '../support/drag/block_in_hand.dart';
import '../support/input/press_character.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

final Finder _hours = find.byKey(const ValueKey('hours'));

Task _from(ClockTime start) => timedTask(
  'last',
  start: 20,
  end: 21,
).copyWith(startTime: () => start, endTime: ClockTime(23, 59));

/// Shows the agenda with hours of [hourHeight], in a window where they do not
/// fit, and scrolls it to its end.
Future<void> _pumpAtEnd(
  WidgetTester tester,
  double hourHeight, {
  List<Task> tasks = const [],
}) async {
  await pumpAgendaDay(
    tester,
    tasks: tasks,
    physicalSize: const Size(1920, 640),
    overrides: [
      initialAgendaSizeProvider.overrideWithValue(
        AgendaSize.standard.withHourHeight(hourHeight),
      ),
    ],
  );
  await turnWheel(tester, agendaSight(tester).center, const Offset(0, 2000));
}

void main() {
  for (final hourHeight in [32.0, 44.0]) {
    for (final start in [ClockTime(23, 45), ClockTime(23, 59)]) {
      testWidgets('with hours of $hourHeight px, a block at $start is whole at '
          'the end of what scrolls, below the end of the hours', (
        tester,
      ) async {
        await _pumpAtEnd(tester, hourHeight, tasks: [_from(start)]);
        final block = tester.getRect(agendaBlock('last'));

        expect(block.height, 19);
        expect(block.bottom, agendaSight(tester).bottom);
        expect(block.bottom, greaterThan(tester.getRect(_hours).bottom));

        // What is past the hours takes the mouse too.
        final foot = block.bottomCenter.translate(0, -1);
        final hand = await BlockInHand.take(tester, 'last', press: foot);
        expect(agendaDragOf(tester)?.isStretching, isTrue);
        await hand.loseMouse();
      }, variant: onWindows);
    }

    testWidgets('with hours of $hourHeight px and no block at the end of the '
        'day, what scrolls ends with them', (tester) async {
      await _pumpAtEnd(
        tester,
        hourHeight,
        tasks: [timedTask('last', start: 21, end: 23)],
      );

      expect(tester.getRect(_hours).bottom, agendaSight(tester).bottom);
      expect(tester.getRect(_hours).height, 18 * hourHeight);
    }, variant: onWindows);
  }

  testWidgets(
    'at the end of the day the lines of the days stop with the hours',
    (tester) async {
      await _pumpAtEnd(tester, 44, tasks: [_from(ClockTime(23, 45))]);

      expect(tester.getRect(_hours).height, 18 * 44);
      for (var day = 21; day <= 27; day++) {
        final column = find.byKey(ValueKey('column:2026-12-$day'));
        expect(tester.getRect(column).bottom, tester.getRect(_hours).bottom);
      }
    },
    variant: onWindows,
  );

  testWidgets('scrolled to a block at the end of the day, the agenda stays '
      'there when another task comes', (tester) async {
    await _pumpAtEnd(tester, 44, tasks: [_from(ClockTime(23, 45))]);
    final place = agendaScroll(tester).pixels;

    await tester
        .container()
        .read(tasksRepositoryProvider)
        .add(timedTask('noon', start: 12, end: 13));
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(Duration.zero);
      expect(agendaScroll(tester).pixels, place);
    }

    expect(agendaBlock('noon'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('the keys bring a block at the end of the day whole into sight', (
    tester,
  ) async {
    await _pumpAtEnd(tester, 44, tasks: [_from(ClockTime(23, 45))]);
    agendaScroll(tester).jumpTo(0);
    await tester.pump();

    await pressCharacter(tester, 'j');
    await tester.pumpAndSettle();

    final block = tester.getRect(agendaBlock('last'));
    expect(block.bottom, lessThanOrEqualTo(agendaSight(tester).bottom));
  }, variant: onWindows);
}
