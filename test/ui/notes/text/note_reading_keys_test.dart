import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/text/note_reading_keys.dart';

import '../../../support/input/press_character.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  late FocusNode reading;
  late FocusNode inside;
  late int edits;
  late int focuses;

  /// Shows the keys around something that also takes the focus, with the focus
  /// on them.
  Future<void> pump(WidgetTester tester) async {
    reading = FocusNode();
    inside = FocusNode();
    final controller = ScrollController();
    addTearDown(reading.dispose);
    addTearDown(inside.dispose);
    addTearDown(controller.dispose);
    edits = 0;
    focuses = 0;
    await pumpThemed(
      tester,
      NoteReadingKeys(
        focusNode: reading,
        controller: controller,
        isReading: true,
        onFocus: () => focuses++,
        onEdit: () => edits++,
        child: SingleChildScrollView(
          controller: controller,
          child: Focus(focusNode: inside, child: const SizedBox(height: 40)),
        ),
      ),
    );
    reading.requestFocus();
    await tester.pump();
  }

  for (final (name, press) in [
    (
      'Enter',
      (WidgetTester tester) => tester.sendKeyEvent(LogicalKeyboardKey.enter),
    ),
    (
      'the Enter of the numeric keypad',
      (WidgetTester tester) =>
          tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter),
    ),
    ('i', (WidgetTester tester) => pressCharacter(tester, 'i')),
    ('e', (WidgetTester tester) => pressCharacter(tester, 'e')),
  ]) {
    testWidgets('$name on the reading goes to the writing', (tester) async {
      await pump(tester);

      expect(await press(tester), isTrue);

      expect(edits, 1);
    });

    testWidgets('$name on what is inside does not', (tester) async {
      await pump(tester);
      inside.requestFocus();
      await tester.pump();

      await press(tester);

      expect(edits, 0);
    });
  }

  testWidgets('it tells when the reading gets the focus, and not when what is '
      'inside does', (tester) async {
    await pump(tester);
    expect(focuses, 1);

    inside.requestFocus();
    await tester.pump();
    expect(focuses, 1);

    reading.requestFocus();
    await tester.pump();
    expect(focuses, 2);
  });

  testWidgets('a held key goes there once, and is used', (tester) async {
    await pump(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    expect(await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter), isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

    expect(edits, 1);
  });

  for (final key in [
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.keyE,
    LogicalKeyboardKey.keyI,
  ]) {
    testWidgets('Ctrl+${key.keyLabel} does not go there', (tester) async {
      await pump(tester);

      await pressWithControl(tester, key);

      expect(edits, 0);
    });
  }
}
