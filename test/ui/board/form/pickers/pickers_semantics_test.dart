import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

SemanticsData _named(String label) {
  return find.semantics.byLabel(label).evaluate().single.getSemanticsData();
}

void _expectChosen(String chosen, {required String other}) {
  expect(_named(chosen).flagsCollection.isToggled, Tristate.isTrue);
  expect(_named(other).flagsCollection.isToggled, Tristate.isFalse);
}

void main() {
  testWidgets('each field that opens a list says whether it is open', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: essayForm());
    const day = 'Dia: quinta-feira, 24 de dezembro de 2026';
    expect(_named(day).flagsCollection.isExpanded, Tristate.isFalse);

    await clickOnForm(tester, 'dayField');

    expect(_named(day).flagsCollection.isExpanded, Tristate.isTrue);
    expect(
      _named('Categoria: Estudo').flagsCollection.isExpanded,
      Tristate.isFalse,
    );
  }, variant: onWindows);

  testWidgets('the calendar says its months, and which day is chosen', (
    tester,
  ) async {
    await pumpTaskForm(tester);

    await clickOnForm(tester, 'dayField');

    expect(find.semantics.byLabel('Mês anterior'), findsOne);
    expect(find.semantics.byLabel('Próximo mês'), findsOne);
    _expectChosen('24 de dezembro', other: '25 de dezembro');
  }, variant: onWindows);

  testWidgets('the lists of hours have the names of their fields, and say '
      'which hour is chosen', (tester) async {
    await pumpTaskForm(tester, form: essayForm());

    await clickOnForm(tester, 'startField');
    // The field and its list.
    expect(find.semantics.byLabel('Início'), findsExactly(2));
    _expectChosen('14:00', other: '14:15');

    await clickOnForm(tester, 'endField');
    expect(find.semantics.byLabel('Fim'), findsExactly(2));
    _expectChosen('15:30, 1h30', other: '15:45, 1h45');
  }, variant: onWindows);

  testWidgets('the categories and their search have names, and each line says '
      'whether it is chosen', (tester) async {
    await pumpTaskForm(tester, form: essayForm());

    await clickOnForm(tester, 'categoryField');

    expect(find.semantics.byLabel('Categorias'), findsOne);
    expect(
      tester.getSemantics(formEditable('find')),
      isSemantics(label: 'Buscar ou criar categoria', isTextField: true),
    );
    _expectChosen('Estudo', other: 'nenhuma');

    await tester.enterText(formEditable('find'), 'sa');
    await tester.pumpAndSettle();
    expect(_named('criar "sa"').flagsCollection.isButton, isTrue);
  }, variant: onWindows);
}
