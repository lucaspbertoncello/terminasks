import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pump/pump_layers.dart';
import 'click_on.dart';

/// Clicks on [part] and waits for what it changes.
Future<void> clickPart(WidgetTester tester, Finder part) async {
  await clickOn(tester, part);
  await tester.pumpAndSettle();
}

/// Writes [text] in the field in [part], which takes the focus.
Future<void> writeIn(WidgetTester tester, Finder part, String text) async {
  await focusField(tester, part);
  await writeText(tester, text);
}

/// Presses Enter in the field that has the focus, as the system tells it.
Future<void> pressEnterInField(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

/// What is written in the field in [part].
String textIn(WidgetTester tester, Finder part) {
  return _editable(tester, part).controller.text;
}

/// Where the cursor is in the field in [part].
TextSelection cursorIn(WidgetTester tester, Finder part) {
  return _editable(tester, part).controller.selection;
}

/// Gives the focus to the field in [part], as the panel does when it opens.
Future<void> focusField(WidgetTester tester, Finder part) async {
  _editable(tester, part).focusNode.requestFocus();
  await tester.pumpAndSettle();
}

EditableText _editable(WidgetTester tester, Finder part) {
  final field = find.descendant(of: part, matching: find.byType(EditableText));
  return tester.widget<EditableText>(field);
}
