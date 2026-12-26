import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../support/input/click_on.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/press_character.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_cursor.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_note_page.dart';
import '../../support/pump/pump_notes.dart';
import '../../support/pump/pump_open_note.dart';
import '../../support/tasks/tasks_in_a_row.dart';

Future<void> _expectToOpen(WidgetTester tester) async {
  expect(await pressCharacter(tester, ':'), isTrue);
  await settleLayer(tester);
  expect(hasFocus(tester, commandLine), isTrue);
  expect(commandText(tester).text, isEmpty);
}

void main() {
  for (final (name, pump)
      in <(String, Future<ProviderContainer> Function(WidgetTester))>[
        ('the board', pumpDay),
        ('the agenda', pumpAgendaDay),
      ]) {
    testWidgets('on $name, : opens the command line and is not written '
        'in it', (tester) async {
      await pump(tester);

      await _expectToOpen(tester);
    }, variant: onWindows);
  }

  testWidgets('from a card with the focus, : opens the line, and leaving it '
      'gives the focus back to the card', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');
    final card = container.read(cardFocusProvider('task1'))..requestFocus();
    await tester.pump();

    await _expectToOpen(tester);
    layersOf(tester).finish();
    await settleLayer(tester);

    expect(card.hasPrimaryFocus, isTrue);
  }, variant: onWindows);

  testWidgets('with the notes open and the focus out of them, : opens the '
      'line', (tester) async {
    await pumpNotes(tester, tasks: tasksInARow(TaskStatus.todo, 2));
    await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
    await tester.pump();

    await _expectToOpen(tester);
    expect(notesPanel, findsOne);
  }, variant: onWindows);

  testWidgets(
    'with the focus in the title of a note, : is written in it, and out of it '
    'it opens the line',
    (tester) async {
      final container = await pumpOpenNote(tester);
      await clickOn(tester, noteTitle);
      await tester.pump();
      expect(hasFocus(tester, noteTitle), isTrue);

      expect(await pressCharacter(tester, ':'), isFalse);
      await settleLayer(tester);
      expect(container.read(openLayerProvider), isNull);

      await tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse);
      await tester.pump();
      await _expectToOpen(tester);
    },
    variant: onWindows,
  );

  for (final layer in const [
    MonthCalendarLayer(),
    HelpLayer(),
    TaskFormLayer(NewTaskTarget()),
  ]) {
    testWidgets('over the ${layer.runtimeType}, : opens no line, and it does '
        'once that closes', (tester) async {
      final container = await pumpDay(tester);
      layersOf(tester).open(layer);
      await settleLayer(tester);

      await pressCharacter(tester, ':');
      await settleLayer(tester);
      expect(commandLine, findsNothing);
      expect(container.read(openLayerProvider), layer);

      layersOf(tester).finish();
      await settleLayer(tester);
      await _expectToOpen(tester);
    }, variant: onWindows);
  }
}
