import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

import '../../support/input/has_focus.dart';
import '../../support/motion/day_scene.dart';
import '../../support/motion/flying_cards.dart';
import '../../support/motion/last_minute.dart';
import '../../support/motion/trip_scene.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/pump/pump_categories_panel.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_notes.dart';
import '../../support/tasks/tasks_in_a_row.dart';

void main() {
  testWidgets('"ver" with a card in the air goes to the agenda, and nothing '
      'is left on its way', (tester) async {
    final container = await pumpTwoTasks(tester);
    await writeCommand(tester, 'ver agenda');
    await takeOff(tester, container);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(wholeFlight);

    expect(agendaPane, findsOne);
    expect(container.read(cardFlightsProvider), isEmpty);
    expect(container.read(taskTripsProvider), isEmpty);
    expect(container.selected, isNull);
  }, variant: onWindows);

  testWidgets('"notas" closes the panel that is open, and opens it again', (
    tester,
  ) async {
    await pumpNotes(tester, tasks: tasksInARow(TaskStatus.todo, 2));
    await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
    await tester.pump();

    await runCommand(tester, 'notas');
    expect(notesPanel, findsNothing);

    await runCommand(tester, 'notas');
    expect(notesPanel, findsOne);
    expect(hasFocus(tester, notesPanel), isTrue);
  }, variant: onWindows);

  testWidgets('"hoje" typed before midnight and run after it opens the new '
      'day', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    container.open(anotherWeek);
    await settleLayer(tester);
    await writeCommand(tester, 'hoje');
    await strike(tester, clock);
    await settleTurn(tester);
    expect(container.openCode, anotherWeek.code);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(container.openCode, friday.code);
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('a panel that a command opens has the focus', (tester) async {
    await pumpTwoTasks(tester);

    await runCommand(tester, 'categorias');

    expect(commandLine, findsNothing);
    expect(hasFocus(tester, categoriesBox), isTrue);
  }, variant: onWindows);
}
