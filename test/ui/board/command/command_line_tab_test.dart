import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_command_line.dart';
import '../../../support/pump/pump_layers.dart';

Future<void> _pressShiftTab(WidgetTester tester) async {
  await pressWithShift(tester, LogicalKeyboardKey.tab);
  await tester.pump();
}

/// Leaves [text] in the line, with the cursor before its last letter.
Future<void> _writeAndGoBack(WidgetTester tester, String text) async {
  await writeText(tester, text);
  commandText(tester).selection = TextSelection.collapsed(
    offset: text.length - 1,
  );
  await tester.pump();
}

void main() {
  for (final (key, press) in <(String, Future<void> Function(WidgetTester))>[
    ('Tab', pressTab),
    ('Shift+Tab', _pressShiftTab),
  ]) {
    for (final (what, written, completed, hints) in const [
      ('with a suggestion', 'no', 'nova ', ['nova <título>']),
      ('with none', 'zz', 'zz', <String>[]),
      ('over a whole name', 'nova ', 'nova ', ['nova <título>']),
      ('over two words', 'fonte pl', 'fonte pl', ['fonte plex']),
    ]) {
      testWidgets('$key $what leaves "$completed", with the cursor at the end, '
          'and stays in the line', (tester) async {
        final log = await pumpCommandLine(tester);
        await _writeAndGoBack(tester, written);

        await press(tester);

        expect(commandText(tester).text, completed);
        expect(
          commandText(tester).selection,
          TextSelection.collapsed(offset: completed.length),
        );
        expect(hintNames(tester), hints);
        expect(hasFocus(tester, commandLine), isTrue);
        expect(log, isEmpty);
      }, variant: onWindows);
    }
  }

  testWidgets('Tab over a text wider than the line brings the cursor at its '
      'end in sight', (tester) async {
    await pumpCommandLine(tester);
    final text = 'nova ${'palavra ' * 40}';
    await writeText(tester, text);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(commandText(tester).selection.extentOffset, 0);
    final field = tester.state<EditableTextState>(commandEditable);
    expect(field.renderEditable.offset.pixels, 0);

    await pressTab(tester);
    await tester.pump();

    expect(commandText(tester).selection.extentOffset, text.length);
    expectCursorInSight(tester);
  }, variant: onWindows);

  for (final (name, held) in [
    ('Alt', LogicalKeyboardKey.altLeft),
    ('Ctrl', LogicalKeyboardKey.controlLeft),
  ]) {
    testWidgets('$name+Tab, which is not for the line, completes nothing', (
      tester,
    ) async {
      await pumpCommandLine(tester);
      await writeText(tester, 'no');

      await tester.sendKeyDownEvent(held);
      await pressTab(tester);
      await tester.sendKeyUpEvent(held);

      expect(commandText(tester).text, 'no');
      expect(hasFocus(tester, commandLine), isTrue);
    }, variant: onWindows);
  }

  testWidgets('what is written after Tab goes on from the command', (
    tester,
  ) async {
    await pumpCommandLine(tester);
    await writeText(tester, 'fo');
    await pressTab(tester);
    expect(hintNames(tester), hasLength(10));

    await writeText(tester, '${commandText(tester).text}pl');
    await tester.pump();

    expect(hintNames(tester), ['fonte plex']);
  }, variant: onWindows);
}
