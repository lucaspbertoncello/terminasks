import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_field.dart';

const TextSelection _all = TextSelection(baseOffset: 0, extentOffset: 3);
const TextSelection _inTheMiddle = TextSelection.collapsed(offset: 1);

void main() {
  testWidgets('Tab that reaches it selects all of it', (tester) async {
    final field = await pumpField(tester, text: 'pão');

    await pressTab(tester);

    expect(field.focus.hasPrimaryFocus, isTrue);
    expect(field.text.selection, _all);
  }, variant: onWindows);

  testWidgets('and Shift+Tab too, also after it was left with the cursor '
      'somewhere', (tester) async {
    final field = await pumpField(tester, text: 'pão');
    field.text.selection = _inTheMiddle;

    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();

    expect(field.focus.hasPrimaryFocus, isTrue);
    expect(field.text.selection, _all);
  }, variant: onWindows);

  testWidgets('one of many lines keeps its cursor', (tester) async {
    final field = await pumpField(tester, text: 'pão', isMultiline: true);
    field.text.selection = _inTheMiddle;

    await pressTab(tester);

    expect(field.focus.hasPrimaryFocus, isTrue);
    expect(field.text.selection, _inTheMiddle);
  }, variant: onWindows);

  testWidgets('a click puts the cursor where it is', (tester) async {
    final field = await pumpField(tester, text: 'pão');

    await tester.tapAt(letterAt(1), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(field.focus.hasPrimaryFocus, isTrue);
    expect(field.text.selection.isCollapsed, isTrue);
  }, variant: onWindows);

  testWidgets('the focus that comes back with the window selects nothing, '
      'also by Alt+Tab', (tester) async {
    FocusManager.instance.listenToApplicationLifecycleChangesIfSupported();
    final field = await pumpField(tester, text: 'pão');
    field.focus.requestFocus();
    await tester.pump();
    field.text.selection = _inTheMiddle;
    await tester.pump();

    hideWindow(tester);
    await tester.pump();
    expect(field.focus.hasPrimaryFocus, isFalse);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.tab);
    showWindow(tester);
    await tester.pump();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);

    expect(field.focus.hasPrimaryFocus, isTrue);
    expect(field.text.selection, _inTheMiddle);
  }, variant: onWindows);
}
