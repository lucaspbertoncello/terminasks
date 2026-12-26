import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../input/has_focus.dart';
import '../input/write_in_note.dart';
import '../notes/notes_list_scene.dart';
import 'pump_note_page.dart';
import 'pump_note_text.dart';

/// Whether the open note is being written, with the keyboard.
bool isInField(WidgetTester tester) {
  return noteField.evaluate().isNotEmpty && hasFocus(tester, noteField);
}

/// Shows a note whose text is [body], with the person already writing at its
/// end, and gives who scrolls it.
Future<ScrollPosition> pumpWriting(
  WidgetTester tester,
  String body, {
  Size physicalSize = const Size(1920, 1080),
}) async {
  final scroll = await pumpNoteText(tester, body, physicalSize: physicalSize);
  if (!isInField(tester)) {
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  }
  await tester.pumpAndSettle();
  expect(isInField(tester), isTrue);
  return scroll;
}

/// Clicks with the mouse at [place] from the corner of the room of the text.
Future<void> clickInText(WidgetTester tester, Offset place) async {
  await tester.tapAt(
    tester.getTopLeft(noteTextPlace) + place,
    kind: PointerDeviceKind.mouse,
  );
  // Another click right after would be the second of two.
  await tester.pump(kDoubleTapTimeout);
}

/// The middle of the letter [column] of the line [line] of the screen, from the
/// corner of the room of the text, when it is not scrolled.
Offset letterPlace(int line, int column) {
  return Offset(18 + 9 * column + 4.5, 16 + 24.0 * line + 12);
}

/// Lets what was written be saved.
Future<void> letSave(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 700));
  await waitForWrite(tester);
}

/// The text that the database has for the open note.
Future<Object?> savedBody(WidgetTester tester) async {
  final rows = await savedRows(tester, 'notes');
  return rows.singleWhere((row) => row['id'] == 'gifts')['body'];
}
