import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_folder_naming.dart';
import '../../../support/pump/pump_notes_list.dart';

void main() {
  for (final key in [
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
  ]) {
    testWidgets('${key.keyLabel} hands the name over and keeps the focus', (
      tester,
    ) async {
      final actions = await pumpRenaming(tester);
      await tester.enterText(nameField, 'sítio');

      await tester.sendKeyEvent(key);
      await tester.pump();

      expect(actions.calls, ['saveFolderName sítio']);
      expect(hasFocus(tester, nameField), isTrue);
    });
  }

  testWidgets('a held Enter hands the name over once', (tester) async {
    final actions = await pumpRenaming(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    final isUsed = await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

    expect(isUsed, isTrue);
    expect(actions.calls, ['saveFolderName casa']);
  }, variant: onWindows);

  testWidgets('Escape closes it', (tester) async {
    final actions = await pumpRenaming(tester);

    final isUsed = await tester.sendKeyEvent(LogicalKeyboardKey.escape);

    expect(isUsed, isTrue);
    expect(actions.calls, ['ask nothing']);
  }, variant: onWindows);

  testWidgets('a click outside changes nothing', (tester) async {
    final actions = await pumpRenaming(tester);
    await tester.enterText(nameField, 'sítio');

    await tester.tapAt(blankPlace, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(actions.calls, isEmpty);
    expect(nameText(tester).text, 'sítio');
    expect(hasFocus(tester, nameField), isFalse);
  }, variant: onWindows);

  testWidgets('a click on its box gives it the focus back', (tester) async {
    await pumpRenaming(tester);
    await tester.tapAt(blankPlace, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    final box = tester.getRect(listPart('field'));
    await tester.tapAt(
      Offset(box.right - 3, box.center.dy),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(hasFocus(tester, nameField), isTrue);
  }, variant: onWindows);

  testWidgets('takes up to 60 letters', (tester) async {
    await pumpRenaming(tester);

    await tester.enterText(nameField, 'a' * 70);

    expect(nameText(tester).text, 'a' * 60);
  });
}
