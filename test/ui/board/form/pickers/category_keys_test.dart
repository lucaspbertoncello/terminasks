import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/input/press_with_control.dart';
import '../../../../support/pixels/ground_of.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

final Finder _list = formPart('picker');

/// Enough of them for the list to scroll.
final List<Category> _dozen = [
  for (var index = 0; index < 12; index++)
    Category(id: '$index', name: 'c$index', color: CategoryColor.cyan),
];

/// The line that is lit; fails when there is not exactly one.
String _marked(WidgetTester tester) {
  final lit = clayPalette(Tone.dark).bg3;
  return [
    for (var index = 0; formPart('row:$index').evaluate().isNotEmpty; index++)
      if (groundOf(tester, formPart('row:$index')) == lit) 'row:$index',
  ].single;
}

/// Opens the list from the keyboard.
Future<void> _openWith(WidgetTester tester, LogicalKeyboardKey key) async {
  while (!hasFocus(tester, formPart('categoryField'))) {
    await pressTab(tester);
  }
  await pressInForm(tester, key);
}

void main() {
  for (final key in [
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.arrowDown,
  ]) {
    testWidgets('${key.debugName} opens it with the focus in the search and '
        'the first line marked', (tester) async {
      await pumpTaskForm(tester, form: essayForm());

      await _openWith(tester, key);

      expect(hasFocus(tester, formEditable('find')), isTrue);
      expect(_marked(tester), 'row:0');
    }, variant: onWindows);
  }

  testWidgets('the arrows walk the lines and go around, and Enter chooses the '
      'marked one', (tester) async {
    final shown = await pumpTaskForm(tester, categories: _dozen);
    await _openWith(tester, LogicalKeyboardKey.enter);

    await pressInForm(tester, LogicalKeyboardKey.arrowUp);
    expect(_marked(tester), 'row:12');
    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    expect(_marked(tester), 'row:0');
    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    expect(_marked(tester), 'row:1');

    shown.log.clear();
    await pressInForm(tester, LogicalKeyboardKey.enter);
    expect(shown.log, ['category c1']);
    expect(_list, findsNothing);
    expect(hasFocus(tester, formPart('categoryField')), isTrue);
  }, variant: onWindows);

  testWidgets('with 12 categories the list scrolls to keep the marked line in '
      'view, and the search stays', (tester) async {
    await pumpTaskForm(tester, categories: _dozen);
    await _openWith(tester, LogicalKeyboardKey.enter);
    final panel = tester.getRect(_list);
    final find = tester.getRect(formPart('find'));
    // 238 of the list, the search, what is between them and the border.
    expect(panel.height, 286);

    for (var press = 0; press < 13; press++) {
      final line = tester.getRect(formPart(_marked(tester)));
      expect(line.top, greaterThanOrEqualTo(find.bottom + 4));
      expect(line.bottom, lessThanOrEqualTo(panel.bottom - 5));
      expect(tester.getRect(formPart('find')), find);
      await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(_marked(tester), 'row:0');
  }, variant: onWindows);

  testWidgets('typing goes back to the first line', (tester) async {
    await pumpTaskForm(tester, categories: _dozen);
    await _openWith(tester, LogicalKeyboardKey.enter);
    await pressInForm(tester, LogicalKeyboardKey.arrowUp);

    await tester.enterText(formEditable('find'), 'c');
    await tester.pumpAndSettle();

    expect(_marked(tester), 'row:0');
    expect(
      tester.getRect(formPart('row:0')).top,
      tester.getRect(formPart('find')).bottom + 4,
    );
  }, variant: onWindows);

  testWidgets('a mouse that moves marks the line under it', (tester) async {
    await pumpTaskForm(tester, form: essayForm());
    await _openWith(tester, LogicalKeyboardKey.enter);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(formPart('row:3')));
    await tester.pumpAndSettle();
    expect(_marked(tester), 'row:3');

    // From there, the keyboard goes on.
    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    expect(_marked(tester), 'row:4');
  }, variant: onWindows);

  testWidgets('Ctrl+Enter chooses the marked line too, and does not save', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, categories: _dozen);
    await _openWith(tester, LogicalKeyboardKey.enter);
    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    shown.log.clear();

    await pressWithControl(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(shown.log, ['category c1']);
    expect(_list, findsNothing);
  }, variant: onWindows);

  testWidgets('a held Enter does not choose twice', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await _openWith(tester, LogicalKeyboardKey.arrowDown);
    shown.log.clear();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(shown.log, hasLength(1));
    expect(_list, findsNothing);
  }, variant: onWindows);

  testWidgets('Esc closes it and gives the focus back to the button', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'categoryField');

    await pressInForm(tester, LogicalKeyboardKey.escape);

    expect(_list, findsNothing);
    expect(hasFocus(tester, formPart('categoryField')), isTrue);
    expect(shown.log, isEmpty);
  }, variant: onWindows);

  for (final (name, isBack, next) in [
    ('Tab', false, 'cancel'),
    ('Shift+Tab', true, 'priority:1'),
  ]) {
    testWidgets('$name closes it and goes on from the button', (tester) async {
      await pumpTaskForm(tester);
      await clickOnForm(tester, 'categoryField');

      if (isBack) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      await pressInForm(tester, LogicalKeyboardKey.tab);
      if (isBack) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      }

      expect(_list, findsNothing);
      expect(hasFocus(tester, formPart(next)), isTrue);
    }, variant: onWindows);
  }
}
