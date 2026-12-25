import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _friday = Day(2026, 12, 25);

Future<void> _scrollTo(WidgetTester tester, double place) async {
  final by = place - agendaScroll(tester).pixels;
  await turnWheel(tester, agendaSight(tester).center, Offset(0, by));
  expect(agendaScroll(tester).pixels, place);
}

/// Saves [task], and says where 14:00 is in each frame until it is on screen.
Future<Set<double>> _placesWhileAdding(WidgetTester tester, Task task) async {
  final tasks = tester.container().read(tasksRepositoryProvider);
  final places = {twoOClock(tester)};
  await tasks.add(task);
  for (var frame = 0; frame < 20; frame++) {
    await tester.pump(Duration.zero);
    places.add(twoOClock(tester));
  }
  return places;
}

void main() {
  final early = timedTask('early', start: 4, end: 5, day: _friday);

  for (final (name, added) in [
    ('the hours start earlier', early),
    ('a strip appears', anyTimeTask('new')),
    ('a strip gains a line', anyTimeTask('fourth')),
  ]) {
    testWidgets('when $name, 14:00 does not move in any frame', (tester) async {
      await pumpAgendaDay(
        tester,
        tasks: added.id == 'fourth' ? twoStrips() : const [],
        physicalSize: const Size(980, 640),
      );
      await _scrollTo(tester, 400);

      final places = await _placesWhileAdding(tester, added);

      expect(places, hasLength(1));
      expect(agendaScroll(tester).pixels, greaterThan(400));
    }, variant: onWindows);
  }

  testWidgets('at the top, it stays at the top', (tester) async {
    await pumpAgendaDay(tester, physicalSize: const Size(980, 640));
    await _scrollTo(tester, 0);

    final places = await _placesWhileAdding(tester, early);

    expect(places, hasLength(2));
    expect(agendaScroll(tester).pixels, 0);
  }, variant: onWindows);

  testWidgets('without where to scroll, the hour moves only what is missing', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      tasks: twoStrips(),
      physicalSize: const Size(980, 640),
    );
    await _scrollTo(tester, 150);
    final before = twoOClock(tester);

    // The 206 px of the strips leave, and only 150 were scrolled.
    await openInAgenda(tester, Day(2026, 12, 31));

    expect(agendaScroll(tester).pixels, 0);
    expect(twoOClock(tester), before - 56);
  }, variant: onWindows);

  testWidgets('near the end, a place that did not exist before is reached at '
      'once', (tester) async {
    await pumpAgendaDay(tester, physicalSize: const Size(980, 640));
    await _scrollTo(tester, agendaScroll(tester).maxScrollExtent);

    final places = await _placesWhileAdding(
      tester,
      early.copyWith(startTime: () => ClockTime(0, 0)),
    );

    expect(places, hasLength(1));
    expect(agendaScroll(tester).pixels, agendaScroll(tester).maxScrollExtent);
  }, variant: onWindows);
}
