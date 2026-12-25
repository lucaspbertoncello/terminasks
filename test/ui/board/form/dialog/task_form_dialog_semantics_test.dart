import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

SemanticsFinder _named(String label) => find.semantics.byLabel(label);

void main() {
  for (final (form, name) in [
    (newForm, 'Nova tarefa'),
    (essayForm, 'Editar tarefa'),
  ]) {
    testWidgets('is a dialog named $name', (tester) async {
      await pumpTaskForm(tester, form: form());

      final dialog = _named(name).evaluate().single.getSemanticsData();

      expect(dialog.role, SemanticsRole.dialog);
      expect(dialog.flagsCollection.scopesRoute, isTrue);
      expect(dialog.flagsCollection.namesRoute, isTrue);
    }, variant: onWindows);
  }

  testWidgets('the fields have their names', (tester) async {
    await pumpTaskForm(tester, form: essayForm());

    for (final (field, name) in [
      ('titleField', 'Título'),
      ('descriptionField', 'Descrição'),
      ('startField', 'Início'),
      ('endField', 'Fim'),
    ]) {
      expect(
        tester.getSemantics(formEditable(field)),
        isSemantics(label: name, isTextField: true),
      );
    }
    for (final name in [
      'Dia: quinta-feira, 24 de dezembro de 2026',
      'Categoria: Estudo',
      'Fechar',
    ]) {
      expect(_named(name), findsOne);
    }
  }, variant: onWindows);

  testWidgets('a form with no category says so', (tester) async {
    final form = TaskFormState.blank(day: formToday, category: null);

    await pumpTaskForm(tester, form: form);

    expect(_named('Categoria: nenhuma'), findsOne);
  }, variant: onWindows);

  testWidgets('the error of the title is linked to the field', (tester) async {
    await pumpTaskForm(tester);
    expect(
      tester.getSemantics(formEditable('titleField')),
      isSemantics(label: 'Título', hint: '', tooltip: ''),
    );

    await pumpTaskForm(tester, form: newForm().copyWith(isTitleMissing: true));

    expect(
      tester.getSemantics(formEditable('titleField')),
      isSemantics(
        label: 'Título',
        hint: 'Dê um título à tarefa.',
        tooltip: 'Dê um título à tarefa.',
      ),
    );
  }, variant: onWindows);

  testWidgets('the ready-made hours are a group, and each one says whether it '
      'is lit', (tester) async {
    await pumpTaskForm(tester);

    expect(_named('Horários prontos'), findsOne);
    for (final (name, isLit) in [
      ('qualquer momento', true),
      ('expediente', false),
    ]) {
      final chip = _named(name).evaluate().single.getSemanticsData();

      expect(
        chip.flagsCollection.isToggled,
        isLit ? Tristate.isTrue : Tristate.isFalse,
        reason: name,
      );
    }
  }, variant: onWindows);

  testWidgets('each priority is read by its name alone, and whether it is '
      'chosen', (tester) async {
    await pumpTaskForm(tester);

    for (final (name, isChosen) in [
      ('baixa', false),
      ('média', true),
      ('alta', false),
      ('extreme', false),
    ]) {
      expect(
        _named(name)
            .evaluate()
            .single
            .getSemanticsData()
            .flagsCollection
            .isChecked,
        isChosen ? CheckedState.isTrue : CheckedState.isFalse,
        reason: name,
      );
    }
  }, variant: onWindows);

  // Who changes the form tells the screen reader, once for each refusal.
  testWidgets('a refusal shows in red at the end, and drawing it tells the '
      'screen reader nothing', (tester) async {
    final shown = await pumpTaskForm(tester);

    shown.form.value = shown.form.value.copyWith(
      failure: () => 'não deu para gravar',
    );
    await tester.pumpAndSettle();

    expect(tester.takeAnnouncements(), isEmpty);
    final failure = find.text('não deu para gravar');
    expect(
      tester.getTopLeft(failure).dy,
      greaterThan(tester.getRect(formPart('categoryField')).bottom),
    );
    expect(tester.widget<Text>(failure).style?.color, const Color(0xFFF08A8E));
  }, variant: onWindows);
}
