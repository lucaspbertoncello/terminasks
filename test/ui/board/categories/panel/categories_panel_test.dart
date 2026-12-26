import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/look/written_pieces.dart';
import '../../../../support/pump/pump_categories_panel.dart';

void main() {
  testWidgets('Enter on a name hands it over with its category', (
    tester,
  ) async {
    final log = await pumpLoggedPanel(tester);

    await writeIn(tester, rowPart('b', 'name'), 'Quintal');
    await pressEnterInField(tester);

    expect(log, ['rename b Quintal']);
  });

  testWidgets('a name that changed outside shows in its field', (tester) async {
    await pumpLoggedPanel(tester);

    await pumpLoggedPanel(
      tester,
      categories: [twoCategories.first, blueCategory('b', 'Quintal')],
    );

    expect(textIn(tester, rowPart('b', 'name')), 'Quintal');
  });

  testWidgets('the fields are read by what they are and stop at 24 letters', (
    tester,
  ) async {
    await pumpLoggedPanel(tester);
    final long = 'a' * 30;

    for (final part in [rowPart('a', 'name'), panelPart('field')]) {
      final field = find.descendant(
        of: part,
        matching: find.byType(EditableText),
      );
      await tester.enterText(field, long);
      expect(textIn(tester, part), 'a' * 24);
    }

    expect(find.bySemanticsLabel('Nome da categoria'), findsNWidgets(2));
    expect(find.bySemanticsLabel('Nova categoria'), findsOne);
  });

  for (final (answer, isAccepted) in [('accepted', true), ('refused', false)]) {
    testWidgets('`excluir` of the question asks to delete, and the question '
        'closes when it is $answer', (tester) async {
      final log = await pumpLoggedPanel(tester, isAccepted: isAccepted);
      await clickPart(tester, rowPart('b', 'delete'));

      await clickPart(tester, rowPart('b', 'confirm'));

      expect(log, ['ask b', 'delete b']);
      expect(panelPart('question'), findsNothing);
      expect(rowPart('b', 'delete'), findsOne);
    });
  }

  testWidgets('the late answer of a deletion leaves open the question about '
      'another line', (tester) async {
    final deleted = Completer<bool>();
    await pumpLoggedPanel(tester, delete: (_) => deleted.future);
    await clickPart(tester, rowPart('a', 'delete'));
    await clickPart(tester, rowPart('a', 'confirm'));
    await clickPart(tester, rowPart('b', 'delete'));

    deleted.complete(true);
    await tester.pumpAndSettle();

    expect(rowPart('b', 'question'), findsOne);
  });

  testWidgets('the line of a category that is gone leaves, also with the focus '
      'on its name', (tester) async {
    await pumpLoggedPanel(tester);
    await focusField(tester, rowPart('b', 'name'));

    await pumpLoggedPanel(tester, categories: [twoCategories.first]);
    await tester.pumpAndSettle();

    expect(panelPart('category:b'), findsNothing);
    expect(panelPart('category:a'), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without any category it says so, faint, and still creates', (
    tester,
  ) async {
    await pumpLoggedPanel(tester, categories: []);

    expect(writtenPieces(tester, panelPart('empty')), [
      (
        'nenhuma categoria ainda. crie a primeira abaixo.',
        clayPalette(Tone.dark).fg3,
        FontWeight.w400,
      ),
    ]);
    expect(panelPart('field'), findsOne);
    expect(panelPart('create'), findsOne);
  });

  testWidgets('a double click on `excluir` of the question deletes once, and '
      'the line may be asked again after a refusal', (tester) async {
    var deleted = Completer<bool>();
    final log = await pumpLoggedPanel(tester, delete: (_) => deleted.future);
    await clickPart(tester, rowPart('b', 'delete'));

    await clickPart(tester, rowPart('b', 'confirm'));
    await clickPart(tester, rowPart('b', 'confirm'));
    expect(log, ['ask b', 'delete b']);
    deleted.complete(false);
    await tester.pumpAndSettle();
    deleted = Completer();
    await clickPart(tester, rowPart('b', 'delete'));
    await clickPart(tester, rowPart('b', 'confirm'));

    expect(log, ['ask b', 'delete b', 'ask b', 'delete b']);
  });
}
