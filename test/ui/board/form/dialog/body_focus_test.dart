import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/form_body_rect.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/scroll/scroll_in.dart';

/// Shows the form of a task in a window lower than the app lets its own be, for
/// most of the body to be out of sight.
Future<ScrollPosition> _pump(WidgetTester tester) async {
  await pumpTaskForm(
    tester,
    form: essayForm(),
    physicalSize: const Size(980, 480),
  );
  return scrollIn(tester, formPart('form'));
}

/// Clicks on the room at the left of the fields, where there is nothing.
Future<void> _clickOnBlank(WidgetTester tester) async {
  await tester.tapAt(
    formBodyRect(tester).centerLeft + const Offset(4, 0),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pumpAndSettle();
}

/// Whether Page Down, and then Home, scroll the body.
Future<bool> _doKeysScroll(WidgetTester tester, ScrollPosition scroll) async {
  await pressInForm(tester, LogicalKeyboardKey.home);
  final top = scroll.pixels;
  await pressInForm(tester, LogicalKeyboardKey.pageDown);
  return top == 0 && scroll.pixels > 0;
}

void main() {
  testWidgets('after a click on a blank of the body, the keys scroll it', (
    tester,
  ) async {
    final scroll = await _pump(tester);

    await _clickOnBlank(tester);

    expect(hasFocus(tester, formPart('titleField')), isFalse);
    expect(await _doKeysScroll(tester, scroll), isTrue);
  }, variant: onWindows);

  testWidgets('and after one that closed a list which had the focus', (
    tester,
  ) async {
    final scroll = await _pump(tester);
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pump();
    await clickOnForm(tester, 'categoryField');
    expect(hasFocus(tester, formPart('find')), isTrue);

    await _clickOnBlank(tester);

    expect(formPart('picker'), findsNothing);
    expect(await _doKeysScroll(tester, scroll), isTrue);
  }, variant: onWindows);

  testWidgets('and after one on a button that keeps no focus, but a radio '
      'button that is clicked keeps its own', (tester) async {
    final scroll = await _pump(tester);
    await _clickOnBlank(tester);
    await pressInForm(tester, LogicalKeyboardKey.end);

    await clickOnForm(tester, 'priority:2');
    expect(hasFocus(tester, formPart('priority:2')), isTrue);

    await clickOnForm(tester, 'repeat:every');
    expect(await _doKeysScroll(tester, scroll), isTrue);
  }, variant: onWindows);

  testWidgets('after a click on a blank of the head, no key scrolls the body, '
      'until one on the body', (tester) async {
    final scroll = await _pump(tester);
    final head =
        tester.getRect(formPart('form')).topCenter + const Offset(0, 8);

    for (var turn = 0; turn < 2; turn++) {
      await tester.tapAt(head, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(await _doKeysScroll(tester, scroll), isFalse);

      await _clickOnBlank(tester);
      expect(await _doKeysScroll(tester, scroll), isTrue);
      await pressInForm(tester, LogicalKeyboardKey.home);
    }
  }, variant: onWindows);

  testWidgets('from a blank of the body, Tab goes on to its first field, and '
      'Shift+Tab to the head', (tester) async {
    await _pump(tester);

    await _clickOnBlank(tester);
    await pressTab(tester);
    expect(hasFocus(tester, formPart('titleField')), isTrue);

    await _clickOnBlank(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await pressTab(tester);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(hasFocus(tester, formPart('close')), isTrue);
  }, variant: onWindows);

  testWidgets('and with the body scrolled, Tab goes on to what is in sight', (
    tester,
  ) async {
    final scroll = await _pump(tester);
    await _clickOnBlank(tester);
    await pressInForm(tester, LogicalKeyboardKey.end);
    expect(scroll.pixels, scroll.maxScrollExtent);
    final top = formBodyRect(tester).top;
    expect(tester.getRect(formPart('descriptionField')).bottom, lessThan(top));
    expect(tester.getRect(formPart('dayField')).bottom, greaterThan(top));

    await pressTab(tester);

    expect(hasFocus(tester, formPart('dayField')), isTrue);
  }, variant: onWindows);
}
