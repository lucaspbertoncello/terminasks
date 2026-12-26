import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../../support/database/refused_writes.dart';
import '../../../../support/input/click_on.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_day.dart';
import '../../../../support/pump/pump_layers.dart';
import '../../../../support/pump/pump_routine_list.dart';
import '../../../../support/pump/pump_until_done.dart';

/// What the line of the routine [id] says of when it happens.
String? _when(WidgetTester tester, String id) {
  final when = find.descendant(
    of: routinePart(id, 'when'),
    matching: find.byType(Text),
    matchRoot: true,
  );
  return tester.widget<Text>(when).data;
}

/// The order of the lines, from the top.
List<String> _order(WidgetTester tester) {
  final ids = sceneRoutines().map((routine) => routine.part.routineId);
  final shown = [
    for (final id in ids)
      if (listPart('routine:$id').evaluate().isNotEmpty) id,
  ];
  double top(String id) => tester.getTopLeft(listPart('routine:$id')).dy;
  return shown..sort((a, b) => top(a).compareTo(top(b)));
}

Future<void> _stop(WidgetTester tester, String id) async {
  await clickAndSettle(tester, routinePart(id, 'stop'));
  await clickAndSettle(tester, routinePart(id, 'confirm'));
}

void main() {
  testWidgets('it shows the routines of the database, each with when it '
      'happens', (tester) async {
    await pumpRoutineListLayer(tester);

    expect(_order(tester), [
      'walk',
      'bed',
      'plants',
      'review',
      'gym',
      'trash',
      'reading',
    ]);
    expect(_when(tester, 'gym'), 'seg, qua, qui · 18:30–19:30 · muda em 29/12');
  }, variant: onWindows);

  testWidgets('a routine that stops leaves the list, and the status bar says '
      'so', (tester) async {
    final container = await pumpRoutineListLayer(tester);

    await clickAndSettle(tester, routinePart('gym', 'stop'));
    await clickOn(tester, routinePart('gym', 'confirm'));
    // The message leaves by itself: it is read as soon as the database answers.
    await waitForDatabase(tester);
    expect(container.read(statusMessageProvider)?.text, 'tarefa fixa parada');
    await settleLayer(tester);

    expect(listPart('routine:gym'), findsNothing);
    expect(hasFocus(tester, routinePart('trash', 'stop')), isTrue);
  }, variant: onWindows);

  testWidgets('a refused stop stays in the list, and the status bar says why', (
    tester,
  ) async {
    final container = await pumpRoutineListLayer(tester);
    final database = container.read(appDatabaseProvider);
    await pumpUntilDone(tester, () async {
      await refuseWrites(database, 'routine_versions');
      return true;
    });

    await _stop(tester, 'gym');

    expect(listPart('routine:gym'), findsOne);
    expect(listPart('question'), findsNothing);
    expect(container.read(statusMessageProvider)?.text, isNotNull);
    expect(hasFocus(tester, routinePart('gym', 'stop')), isTrue);
  }, variant: onWindows);

  testWidgets('the day turns with it open, and the list is of the new day', (
    tester,
  ) async {
    final container = await pumpRoutineListLayer(tester);

    container.read(todayProvider.notifier).turnTo(Day(2026, 12, 29));
    await settleLayer(tester);

    expect(routineBox, findsOne);
    // The day of its change: what it changes to is in force.
    expect(_when(tester, 'gym'), 'seg, qua · 19:00–20:00');
    expect(_when(tester, 'walk'), 'sáb e dom · 06:00–07:00');
  }, variant: onWindows);
}
