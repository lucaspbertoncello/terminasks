import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/fields/repeat_field.dart';

import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_themed.dart';

SemanticsFinder _named(String label) => find.semantics.byLabel(label);

/// Shows the field with Thursday marked in the chosen days.
Future<void> _pumpField(WidgetTester tester) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: RepeatField(
        repetition: Repetition.none.choosing(RepetitionKind.chosen, weekday: 4),
        onChoose: (_) {},
        onToggle: (_) {},
      ),
    ),
  );
}

void main() {
  testWidgets('the choices are the group Repetir, and each one says whether it '
      'is the chosen one, not that it is a button', (tester) async {
    await _pumpField(tester);

    expect(_named('Repetir'), findsOne);
    for (final (name, isChosen) in [
      ('não repete', false),
      ('todo dia', false),
      ('seg a sex', false),
      ('escolher dias', true),
    ]) {
      final flags = _named(name)
          .evaluate()
          .single
          .getSemanticsData()
          .flagsCollection;

      expect(flags.isInMutuallyExclusiveGroup, isTrue, reason: name);
      expect(
        flags.isChecked,
        isChosen ? CheckedState.isTrue : CheckedState.isFalse,
        reason: name,
      );
      expect(flags.isButton, isFalse, reason: name);
    }
  }, variant: onWindows);

  testWidgets('the days are the group Dias da semana, each by its full name, '
      'marked or not', (tester) async {
    await _pumpField(tester);

    expect(_named('Dias da semana'), findsOne);
    for (final (name, isMarked) in [
      ('segunda-feira', false),
      ('terça-feira', false),
      ('quarta-feira', false),
      ('quinta-feira', true),
      ('sexta-feira', false),
      ('sábado', false),
      ('domingo', false),
    ]) {
      expect(
        _named(name)
            .evaluate()
            .single
            .getSemanticsData()
            .flagsCollection
            .isToggled,
        isMarked ? Tristate.isTrue : Tristate.isFalse,
        reason: name,
      );
    }
  }, variant: onWindows);
}
