import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/shared/popover/list_divider.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/look/today_scene.dart';
import '../../../../support/oracle/layout_expectations.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

final Finder _list = formPart('picker');
final Category _first = todayScene().categories.first;

Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(formEditable('find'), text);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a click chooses a category, closes the list and gives the focus '
      'back to the button', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'categoryField');
    expect(hasFocus(tester, formEditable('find')), isTrue);

    await clickOnForm(tester, 'row:0');

    expect(shown.log, ['category ${_first.name}']);
    expect(_list, findsNothing);
    expect(hasFocus(tester, formPart('categoryField')), isTrue);
  }, variant: onWindows);

  testWidgets('nenhuma is the last one, and leaves the task with none', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'categoryField');

    await clickOnForm(tester, 'row:${todayScene().categories.length}');

    expect(shown.log, ['category null']);
  }, variant: onWindows);

  testWidgets('with no category there is only nenhuma', (tester) async {
    await pumpTaskForm(
      tester,
      form: essayForm().copyWith(category: () => null),
      categories: const [],
    );

    await clickOnForm(tester, 'categoryField');

    expect(formPart('row:0'), findsOneWidget);
    expect(formPart('row:1'), findsNothing);
    expect(formPart('create'), findsNothing);
    expect(
      find.descendant(of: formPart('row:0'), matching: find.text('em uso')),
      findsOneWidget,
    );
  }, variant: onWindows);

  testWidgets('the search takes 24 letters', (tester) async {
    await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'categoryField');

    await _search(tester, 'a' * 30);

    expect(writtenInForm(tester, 'find'), 'a' * 24);
  }, variant: onWindows);

  for (final (typed, found, dividers) in [
    ('sa', findsOneWidget, findsOneWidget),
    ('viagem', findsNothing, findsNothing),
  ]) {
    testWidgets('a line parts the name to create from what "$typed" finds, if '
        'anything', (tester) async {
      await pumpTaskForm(tester, form: essayForm());
      await clickOnForm(tester, 'categoryField');

      await _search(tester, typed);

      expect(formPart('create'), findsOneWidget);
      expect(formPart('row:0'), found);
      expect(find.byType(ListDivider), dividers);
    }, variant: onWindows);
  }

  testWidgets('Enter creates the name that was typed, closes the list and '
      'gives the focus back', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'categoryField');
    await _search(tester, '  viagem ');

    await pressInForm(tester, LogicalKeyboardKey.enter);

    expect(shown.log, ['create viagem']);
    expect(_list, findsNothing);
    expect(hasFocus(tester, formPart('categoryField')), isTrue);
  }, variant: onWindows);

  testWidgets('a name that cannot be created leaves the list open and the name '
      'selected', (tester) async {
    await pumpTaskForm(
      tester,
      form: essayForm(),
      onCreateCategory: (_) async => false,
    );
    await clickOnForm(tester, 'categoryField');
    await _search(tester, 'viagem');

    await clickOnForm(tester, 'create');

    final field = tester.widget<EditableText>(formEditable('find'));
    expect(_list, findsOneWidget);
    expect(field.focusNode.hasFocus, isTrue);
    expect(
      field.controller.selection,
      const TextSelection(baseOffset: 0, extentOffset: 6),
    );
  }, variant: onWindows);

  testWidgets('while a category is being created nothing else is asked, and '
      'after a refusal it can be', (tester) async {
    final answer = Completer<bool>();
    final shown = await pumpTaskForm(
      tester,
      form: essayForm(),
      onCreateCategory: (_) => answer.future,
    );
    await clickOnForm(tester, 'categoryField');
    await _search(tester, 'tra');
    await pressInForm(tester, LogicalKeyboardKey.arrowUp);

    await pressInForm(tester, LogicalKeyboardKey.enter);
    await pressInForm(tester, LogicalKeyboardKey.enter);
    await clickOnForm(tester, 'row:0');
    expect(shown.log, ['create tra']);
    expect(_list, findsOneWidget);

    answer.complete(false);
    await tester.pumpAndSettle();
    await pressInForm(tester, LogicalKeyboardKey.enter);
    expect(shown.log, ['create tra', 'create tra']);
  }, variant: onWindows);

  testWidgets('a list that closed while a category was being created stays '
      'closed', (tester) async {
    final answer = Completer<bool>();
    await pumpTaskForm(
      tester,
      form: essayForm(),
      onCreateCategory: (_) => answer.future,
    );
    await clickOnForm(tester, 'categoryField');
    await _search(tester, 'viagem');
    await pressInForm(tester, LogicalKeyboardKey.enter);
    await pressInForm(tester, LogicalKeyboardKey.escape);
    await clickOnForm(tester, 'titleField');

    answer.complete(true);
    await tester.pumpAndSettle();

    expect(_list, findsNothing);
    expect(hasFocus(tester, formPart('titleField')), isTrue);
  }, variant: onWindows);

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('it is on whole pixels at $pixelRatio', (tester) async {
      await pumpTaskForm(tester, form: essayForm(), pixelRatio: pixelRatio);
      await tester.ensureVisible(formPart('categoryField'));
      await tester.pumpAndSettle();
      await clickOnForm(tester, 'categoryField');
      await _search(tester, 'sa');

      expectWholePixels([
        for (final name in ['picker', 'find', 'row:0', 'create', 'plus'])
          tester.getRect(formPart(name)),
      ], pixelRatio);
    }, variant: onWindows);
  }
}
