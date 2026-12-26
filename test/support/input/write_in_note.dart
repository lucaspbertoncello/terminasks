import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/text/note_field.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';

import '../notes/shown_arrows.dart';
import 'press_with_control.dart';

/// The text of the open note where it is written.
final Finder noteField = find.descendant(
  of: find.byType(NoteField),
  matching: find.byType(EditableText),
);

/// What is in [noteField], also while the note is read.
NoteTextController noteFieldText(WidgetTester tester) {
  return tester
      .widget<NoteField>(find.byType(NoteField, skipOffstage: false))
      .controller;
}

/// The same, with an arrow for each address put away.
String shownInNote(WidgetTester tester) {
  final controller = noteFieldText(tester);
  return shownArrows(controller.text, controller.marks);
}

/// What the keyboard of the system writes in the place of the selection, all at
/// once. The letters are still being composed with [isComposing].
Future<void> insertInNote(
  WidgetTester tester,
  String text, {
  bool isComposing = false,
}) async {
  final TextEditingValue(text: before, :selection, :composing) = noteFieldText(
    tester,
  ).value;
  final replaced = composing.isValid ? composing : selection;
  final end = replaced.start + text.length;
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: before.replaceRange(replaced.start, replaced.end, text),
      selection: TextSelection.collapsed(offset: end),
      composing: isComposing
          ? TextRange(start: replaced.start, end: end)
          : TextRange.empty,
    ),
  );
  await tester.pump();
}

/// Writes [text] letter by letter.
Future<void> typeInNote(WidgetTester tester, String text) async {
  for (final letter in text.split('')) {
    await insertInNote(tester, letter);
  }
}

/// Presses Enter, which breaks the line when the app does not take the key.
Future<void> pressEnterInNote(WidgetTester tester) async {
  final isTaken = await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  if (!isTaken) {
    await insertInNote(tester, '\n');
  }
  await tester.pump();
}

/// Undoes the last change.
Future<void> undoInNote(WidgetTester tester) {
  return pressWithControl(tester, LogicalKeyboardKey.keyZ);
}

/// Lets go by the time in which two changes are undone together.
Future<void> waitInNote(WidgetTester tester) {
  return tester.pump(const Duration(milliseconds: 500));
}
