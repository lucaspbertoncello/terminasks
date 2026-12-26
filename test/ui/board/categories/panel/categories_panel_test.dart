import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/input/click_on.dart';
import '../../../../support/look/written_pieces.dart';
import '../../../../support/pump/pump_categories_panel.dart';

Category _category(String id, String name) {
  return Category(id: id, name: name, color: CategoryColor.blue);
}

final List<Category> _two = [_category('a', 'Casa'), _category('b', 'Horta')];

Future<List<String>> _pump(
  WidgetTester tester, {
  List<Category>? categories,
  Future<bool> Function(String id)? delete,
  bool isAccepted = true,
}) async {
  final log = <String>[];
  await pumpCategoriesPanel(
    tester,
    loggedCategoriesPanel(
      categories ?? _two,
      log: log,
      delete: delete,
      isAccepted: isAccepted,
    ),
  );
  return log;
}

Future<void> _click(WidgetTester tester, Finder part) async {
  await clickOn(tester, part);
  await tester.pumpAndSettle();
}

/// Writes [text] in the field in [part] and presses Enter.
Future<void> _write(WidgetTester tester, Finder part, String text) async {
  final field = find.descendant(of: part, matching: find.byType(EditableText));
  await tester.enterText(field, text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Enter on a name hands it over with its category', (
    tester,
  ) async {
    final log = await _pump(tester);

    await _write(tester, rowPart('b', 'name'), 'Quintal');

    expect(log, ['rename b Quintal']);
  });

  testWidgets('a name that changed outside shows in its field', (tester) async {
    await _pump(tester);

    await _pump(tester, categories: [_two.first, _category('b', 'Quintal')]);

    expect(textIn(tester, rowPart('b', 'name')), 'Quintal');
  });

  testWidgets('the fields are read by what they are and stop at 24 letters', (
    tester,
  ) async {
    await _pump(tester);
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
      final log = await _pump(tester, isAccepted: isAccepted);
      await _click(tester, rowPart('b', 'delete'));

      await _click(tester, rowPart('b', 'confirm'));

      expect(log, ['ask b', 'delete b']);
      expect(panelPart('question'), findsNothing);
      expect(rowPart('b', 'delete'), findsOne);
    });
  }

  testWidgets('the late answer of a deletion leaves open the question about '
      'another line', (tester) async {
    final deleted = Completer<bool>();
    await _pump(tester, delete: (_) => deleted.future);
    await _click(tester, rowPart('a', 'delete'));
    await _click(tester, rowPart('a', 'confirm'));
    await _click(tester, rowPart('b', 'delete'));

    deleted.complete(true);
    await tester.pumpAndSettle();

    expect(rowPart('b', 'question'), findsOne);
  });

  testWidgets('the line of a category that is gone leaves, also with the focus '
      'on its name', (tester) async {
    await _pump(tester);
    await focusField(tester, rowPart('b', 'name'));

    await _pump(tester, categories: [_two.first]);
    await tester.pumpAndSettle();

    expect(panelPart('category:b'), findsNothing);
    expect(panelPart('category:a'), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without any category it says so, faint, and still creates', (
    tester,
  ) async {
    await _pump(tester, categories: []);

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
}
