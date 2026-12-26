import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../input/click_on.dart';
import '../input/press_character.dart';
import 'pump_calendar.dart';
import 'pump_cards.dart';
import 'pump_layers.dart';
import 'pump_task_form.dart';

/// Takes the board of today's app to a [state] of `board_look.json` in which
/// something is over it, by the keys and the mouse, as when it was measured. The
/// mouse stays where it clicked.
///
/// Throws an [ArgumentError] when nothing here leads to it.
Future<void> openOverBoard(WidgetTester tester, String state) async {
  switch (state) {
    case 'cursor':
      await _press(tester, ['j', 'l', 'j']);
    case 'deleteQuestion':
      await _press(tester, ['j', 'l', 'd']);
    case 'help':
      await _press(tester, ['?']);
    case 'calendar':
      await clickOnDate(tester);
    case 'formNew':
      await _openNew(tester);
    case 'formMissingTitle':
      await _openNew(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settleLayer(tester);
    case 'formEdit':
      await openTask(tester, _edited);
    case 'formDelete':
      await _openEdited(tester, 'delete');
    case 'pickDay':
      await _openNew(tester);
      await _click(tester, formPart('dayField'));
    case 'pickStart':
      await _openEdited(tester, 'startField');
    case 'pickEnd':
      await _openEdited(tester, 'endField');
    case 'pickCategory':
      await _openEdited(tester, 'categoryField');
    case 'pickCategoryNew':
      await _openEdited(tester, 'categoryField');
      await writeText(tester, 'Sa');
    case 'toast':
      await _createForTomorrow(tester);
    case 'dragging':
      await _dragMeasuredCard(tester);
    default:
      throw ArgumentError.value(state, 'state', 'Nothing leads to it');
  }
}

/// The task that was open in the form.
const String _edited = 'essay';

Future<void> _press(WidgetTester tester, List<String> characters) async {
  for (final character in characters) {
    await pressCharacter(tester, character);
    await settleLayer(tester);
  }
}

Future<void> _click(WidgetTester tester, Finder part) async {
  await clickOn(tester, part);
  await settleLayer(tester);
}

Future<void> _openNew(WidgetTester tester) => _press(tester, ['n']);

/// Opens the form of [_edited], and clicks on its [part].
Future<void> _openEdited(WidgetTester tester, String part) async {
  await openTask(tester, _edited);
  await _click(tester, formPart(part));
}

/// The notice is over the board while the new task goes to another day.
Future<void> _createForTomorrow(WidgetTester tester) async {
  await _openNew(tester);
  await writeText(tester, 'Embrulhar os presentes');
  await _click(tester, formPart('dayField'));
  await _click(tester, calendarDay(Day(2026, 12, 25)));
  await _click(tester, formPart('submit'));
}

/// Takes `dinner` from what is to do to what is under way. It is still in the
/// hand when the test ends.
Future<void> _dragMeasuredCard(WidgetTester tester) async {
  final press = tester.getCenter(cardPart('dinner', 'title'));
  final mouse = await tester.startGesture(press, kind: PointerDeviceKind.mouse);
  final way = Offset(1198 - press.dx, -60);
  for (final part in [0.1, 0.4, 0.7, 1.0]) {
    await mouse.moveTo(press + way * part);
    await tester.pump();
  }
}
