import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/click_on.dart';
import '../../../../support/pump/pump_categories_panel.dart';

void main() {
  for (final (way, send) in [
    (
      'Enter',
      (WidgetTester tester) async {
        await tester.testTextInput.receiveAction(TextInputAction.done);
      },
    ),
    (
      'the button',
      (WidgetTester tester) async {
        await clickOn(tester, panelPart('create'));
      },
    ),
  ]) {
    for (final (answer, isAccepted, left) in [
      ('empties the field when it is created', true, ''),
      ('keeps the text when it is refused', false, 'Quintal'),
    ]) {
      testWidgets('$way asks for the new category and $answer', (tester) async {
        final log = <String>[];
        await pumpCategoriesPanel(
          tester,
          loggedCategoriesPanel([], log: log, isAccepted: isAccepted),
        );
        final field = find.descendant(
          of: panelPart('field'),
          matching: find.byType(EditableText),
        );
        await tester.showKeyboard(field);
        tester.testTextInput.enterText('Quintal');

        await send(tester);
        await tester.pumpAndSettle();

        expect(log, ['create Quintal']);
        expect(textIn(tester, panelPart('field')), left);
      });
    }
  }

  testWidgets('what is written while a category is created stays', (
    tester,
  ) async {
    final answer = Completer<bool>();
    final log = await pumpLoggedPanel(tester, create: (_) => answer.future);
    await writeIn(tester, panelPart('field'), 'Quintal');
    await pressEnterInField(tester);
    await writeIn(tester, panelPart('field'), 'Rua');

    answer.complete(true);
    await tester.pumpAndSettle();

    expect(log, ['create Quintal']);
    expect(textIn(tester, panelPart('field')), 'Rua');
  });

  testWidgets('a double click on `+ criar` asks once, and again after the '
      'answer', (tester) async {
    var answer = Completer<bool>();
    final log = await pumpLoggedPanel(tester, create: (_) => answer.future);
    await writeIn(tester, panelPart('field'), 'Quintal');

    await clickPart(tester, panelPart('create'));
    await clickPart(tester, panelPart('create'));
    expect(log, ['create Quintal']);
    answer.complete(false);
    await tester.pumpAndSettle();
    answer = Completer();
    await clickPart(tester, panelPart('create'));

    expect(log, ['create Quintal', 'create Quintal']);
  });
}
