import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/item/agenda_plate.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';

import '../support/clock/moved_clock.dart';
import '../support/input/press_character.dart';
import '../support/motion/last_minute.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _thursday = Day(2026, 12, 24);
final Day _sunday = Day(2026, 12, 27);

/// Two open tasks of [day], one with hours, and a done one.
List<Task> _tasksOf(Day day) {
  return [
    timedTask('noon', start: 12, end: 14, day: day),
    anyTimeTask('any', day: day),
    timedTask(
      'run',
      start: 7,
      end: 8,
      day: day,
    ).copyWith(status: TaskStatus.done),
  ];
}

/// Shows the agenda at the last minute of [day], which has [_tasksOf] it.
Future<(ProviderContainer, MovedClock)> _pumpEndOf(
  WidgetTester tester,
  Day day,
) {
  return pumpLastMinute(
    tester,
    view: AppView.agenda,
    start: DateTime(day.year, day.month, day.dayOfMonth, 23, 59),
    tasks: _tasksOf(day),
  );
}

/// Takes the clock to the midnight after [day] and lets the turn end: it is told
/// at once, and nothing flies.
Future<void> _turn(WidgetTester tester, MovedClock clock, Day day) async {
  final next = day.addDays(1);
  clock.reach(tester, DateTime(next.year, next.month, next.dayOfMonth));
  for (var frame = 0; frame < 60; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.container().read(cardFlightsProvider), isEmpty);
  }
  expect(tester.container().toasts, [turnText]);
  await settleTurn(tester);
}

/// Expects [item] to be inside the day [day] of the agenda, from side to side.
void _expectOn(WidgetTester tester, Finder item, Day day) {
  final column = tester.getRect(agendaDay(day));
  final found = tester.getRect(item);
  expect(found.left, greaterThanOrEqualTo(column.left));
  expect(found.right, lessThanOrEqualTo(column.right));
}

/// The chip of the task [id] in the strip of the late ones.
Finder _lateChip(String id) {
  return find.descendant(
    of: find.byKey(const ValueKey('late')),
    matching: agendaChip(id),
  );
}

/// The plate that the task [id] left in its hours.
Finder _plateOf(String id) {
  return find.ancestor(
    of: agendaBlock(id),
    matching: find.byType(AgendaPlate),
    matchRoot: true,
  );
}

void main() {
  testWidgets('at midnight the agenda opens the new today, with what was open '
      'late in it, and only what had hours leaves a plate', (tester) async {
    final (container, clock) = await _pumpEndOf(tester, _thursday);
    final friday = _thursday.addDays(1);
    expect(agendaChip('noon'), findsNothing);
    expect(_plateOf('noon'), findsNothing);

    await _turn(tester, clock, _thursday);

    expect(container.read(todayProvider), friday);
    expect(container.openCode, friday.code);
    for (final id in ['noon', 'any']) {
      _expectOn(tester, _lateChip(id), friday);
    }
    expect(_plateOf('noon'), findsOneWidget);
    _expectOn(tester, agendaBlock('noon'), _thursday);
    expect(agendaBlock('any'), findsNothing);
    _expectOn(tester, agendaBlock('run'), _thursday);
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('at the midnight of a sunday the new week opens, and the one '
      'before keeps the plate', (tester) async {
    final (container, clock) = await _pumpEndOf(tester, _sunday);
    final monday = _sunday.addDays(1);

    await _turn(tester, clock, _sunday);

    expect(container.openCode, monday.code);
    expect(agendaDay(_sunday), findsNothing);
    expect(agendaDay(monday), findsOneWidget);
    for (final id in ['noon', 'any']) {
      _expectOn(tester, _lateChip(id), monday);
    }
    expect(agendaBlock('noon'), findsNothing);

    await pressCharacter(tester, '[');
    await settleTurn(tester);

    expect(container.openCode, _sunday.code);
    expect(_plateOf('noon'), findsOneWidget);
    _expectOn(tester, agendaBlock('noon'), _sunday);
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('with another day open, the turn is told and the agenda stays on '
      'it', (tester) async {
    final (container, clock) = await _pumpEndOf(tester, _thursday);
    final tuesday = _thursday.addDays(-2);
    await openInAgenda(tester, tuesday);

    await _turn(tester, clock, _thursday);

    expect(container.read(todayProvider), _thursday.addDays(1));
    expect(container.openCode, tuesday.code);
    _expectOn(tester, _lateChip('noon'), _thursday.addDays(1));
    expect(_plateOf('noon'), findsOneWidget);
    await letNoticesLeave(tester);
  }, variant: onWindows);
}
