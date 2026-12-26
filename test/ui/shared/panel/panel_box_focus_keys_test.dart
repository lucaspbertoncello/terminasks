import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/input/click_on.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_panel_box.dart';
import '../../../support/pump/pump_scroll_keys.dart';

void main() {
  testWidgets('from a button, Space presses it and the other keys scroll', (
    tester,
  ) async {
    var presses = 0;
    final button = testFocus();
    await pumpPanelBox(
      tester,
      first: panelBoxButton(() => presses++, focusNode: button),
    );
    button.requestFocus();
    await tester.pump();

    await pressAndRest(tester, LogicalKeyboardKey.space);
    expect((presses, panelBoxScroll(tester).pixels), (1, 0));

    await pressAndRest(tester, LogicalKeyboardKey.arrowDown);
    expect((presses, panelBoxScroll(tester).pixels), (1, 40));
    expect(button.hasPrimaryFocus, isTrue);
  }, variant: onWindows);

  testWidgets('in a text field every key is of the text', (tester) async {
    final text = TextEditingController(text: 'casa');
    addTearDown(text.dispose);
    final field = testFocus();
    await pumpPanelBox(
      tester,
      first: TerminalTextField(
        controller: text,
        focusNode: field,
        semanticLabel: 'nome',
        style: TerminalTypography(font: AppFont.geist).field,
      ),
    );
    field.requestFocus();
    await tester.pumpAndSettle();

    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.end,
      LogicalKeyboardKey.pageDown,
      LogicalKeyboardKey.space,
    ]) {
      await pressAndRest(tester, key);
      expect(panelBoxScroll(tester).pixels, 0, reason: key.keyLabel);
    }
  }, variant: onWindows);

  testWidgets('a click on a blank of the box, which takes the focus from a '
      'button, leaves the keys with it', (tester) async {
    final button = testFocus();
    await pumpPanelBox(
      tester,
      first: panelBoxButton(() {}, focusNode: button),
      focusNode: testFocus(),
    );
    button.requestFocus();
    await tester.pump();

    await clickOn(tester, shownPanelBox);
    await tester.pump();
    expect(button.hasFocus, isFalse);
    await pressAndRest(tester, LogicalKeyboardKey.arrowDown);

    expect(panelBoxScroll(tester).pixels, 40);
  }, variant: onWindows);

  testWidgets('a key held since it pressed a button scrolls nothing, though '
      'the focus went to the box', (tester) async {
    final box = testFocus();
    final button = testFocus();
    await pumpPanelBox(
      tester,
      first: panelBoxButton(box.requestFocus, focusNode: button),
      focusNode: box,
    );
    button.requestFocus();
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(box.hasPrimaryFocus, isTrue);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(panelBoxScroll(tester).pixels, 0);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);

    // One that was pressed here goes on.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(panelBoxScroll(tester).pixels, 80);
  }, variant: onWindows);
}
