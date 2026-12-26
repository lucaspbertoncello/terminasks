import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';

import '../../../../support/input/field_gestures.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_living_panel.dart';

final List<Category> _three = [...twoCategories, blueCategory('c', 'Mar')];

final Finder _newName = panelPart('field');

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Presses `excluir` of the line [id], and then the one of its question, with
/// the mouse or with [isByKeyboard] the keys.
Future<void> _delete(
  WidgetTester tester,
  String id, {
  required bool isByKeyboard,
}) async {
  await clickPart(tester, rowPart(id, 'delete'));
  if (!isByKeyboard) {
    return clickPart(tester, rowPart(id, 'confirm'));
  }
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await _press(tester, LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  expect(hasFocus(tester, rowPart(id, 'confirm')), isTrue);
  await _press(tester, LogicalKeyboardKey.enter);
}

void main() {
  testWidgets('it opens on the first name, with the cursor at its start', (
    tester,
  ) async {
    await pumpLoggedPanel(tester);
    await tester.pumpAndSettle();

    expect(hasFocus(tester, rowPart('a', 'name')), isTrue);
    expect(
      cursorIn(tester, rowPart('a', 'name')),
      const TextSelection.collapsed(offset: 0),
    );
  }, variant: onWindows);

  testWidgets('without any category it opens on the new one', (tester) async {
    await pumpLoggedPanel(tester, categories: []);
    await tester.pumpAndSettle();

    expect(hasFocus(tester, _newName), isTrue);
  }, variant: onWindows);

  testWidgets('a color keeps the focus when the arrows choose it', (
    tester,
  ) async {
    await pumpLoggedPanel(tester);
    await clickPart(tester, rowPart('b', 'color:7'));

    await _press(tester, LogicalKeyboardKey.arrowRight);

    expect(hasFocus(tester, rowPart('b', 'color:0')), isTrue);
  }, variant: onWindows);

  testWidgets('`excluir` goes to `manter`, and `manter` back to `excluir`', (
    tester,
  ) async {
    await pumpLoggedPanel(tester);

    await clickPart(tester, rowPart('b', 'delete'));
    final asked = hasFocus(tester, rowPart('b', 'keep'));
    await _press(tester, LogicalKeyboardKey.enter);

    expect(asked, isTrue);
    expect(panelPart('question'), findsNothing);
    expect(hasFocus(tester, rowPart('b', 'delete')), isTrue);
  }, variant: onWindows);

  for (final isListLate in [false, true]) {
    for (final isByKeyboard in [false, true]) {
      final way = isByKeyboard ? 'by the keys' : 'with the mouse';
      final order = isListLate ? 'before' : 'after';
      testWidgets('deleted $way, with the answer $order the list, the focus '
          'goes to the next line, to the one before the last, and to the new '
          'one', (tester) async {
        await pumpLivingPanel(
          tester,
          categories: _three,
          isListLate: isListLate,
        );

        await _delete(tester, 'b', isByKeyboard: isByKeyboard);
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pumpAndSettle();
        expect(panelPart('category:b'), findsNothing);
        expect(hasFocus(tester, rowPart('c', 'delete')), isTrue);

        await _delete(tester, 'c', isByKeyboard: isByKeyboard);
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pumpAndSettle();
        expect(panelPart('category:c'), findsNothing);
        expect(hasFocus(tester, rowPart('a', 'delete')), isTrue);

        await _delete(tester, 'a', isByKeyboard: isByKeyboard);
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pumpAndSettle();
        expect(panelPart('empty'), findsOne);
        expect(hasFocus(tester, _newName), isTrue);
      }, variant: onWindows);
    }
  }

  testWidgets('a deletion that is refused closes the question and goes back to '
      '`excluir`', (tester) async {
    await pumpLivingPanel(tester, categories: _three, isAccepted: false);

    await _delete(tester, 'b', isByKeyboard: false);

    expect(panelPart('question'), findsNothing);
    expect(hasFocus(tester, rowPart('b', 'delete')), isTrue);
  }, variant: onWindows);

  testWidgets('the question about a category that goes another way goes with '
      'it, and the focus to the next line', (tester) async {
    final list = await pumpLivingPanel(tester, categories: _three);
    await clickPart(tester, rowPart('b', 'delete'));

    list.drop('b');
    await tester.pumpAndSettle();

    expect(panelPart('question'), findsNothing);
    expect(hasFocus(tester, rowPart('c', 'delete')), isTrue);
  }, variant: onWindows);

  testWidgets(
    'a line that goes takes no focus from who is writing in another',
    (tester) async {
      final list = await pumpLivingPanel(tester, categories: _three);
      await clickPart(tester, rowPart('b', 'delete'));
      await focusField(tester, rowPart('a', 'name'));

      list.drop('b');
      await tester.pumpAndSettle();

      expect(panelPart('question'), findsNothing);
      expect(hasFocus(tester, rowPart('a', 'name')), isTrue);
    },
  );

  for (final isAccepted in [true, false]) {
    final answer = isAccepted ? 'created' : 'refused';
    testWidgets('a new category that is $answer leaves the focus on its field, '
        'by Enter and by the button', (tester) async {
      await pumpLoggedPanel(tester, isAccepted: isAccepted);

      await writeIn(tester, _newName, 'Quintal');
      await pressEnterInField(tester);
      final afterEnter = hasFocus(tester, _newName);
      await writeIn(tester, _newName, 'Rua');
      await clickPart(tester, panelPart('create'));

      expect(afterEnter, isTrue);
      expect(hasFocus(tester, _newName), isTrue);
      expect(textIn(tester, _newName), isAccepted ? '' : 'Rua');
    }, variant: onWindows);
  }

  testWidgets('Tab goes around: the name, the color and `excluir` of each '
      'line, or the two of the question, and then the new one', (tester) async {
    await pumpLoggedPanel(tester);
    await clickPart(tester, rowPart('a', 'delete'));
    await focusField(tester, rowPart('a', 'name'));

    for (final place in [
      rowPart('a', 'confirm'),
      rowPart('a', 'keep'),
      rowPart('b', 'name'),
      rowPart('b', 'color:0'),
      rowPart('b', 'delete'),
      _newName,
      panelPart('create'),
      rowPart('a', 'name'),
    ]) {
      await pressTab(tester);
      expect(hasFocus(tester, place), isTrue, reason: '$place');
    }
  }, variant: onWindows);
}
