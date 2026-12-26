import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/input/click_on.dart';
import '../../../../support/pixels/ground_of.dart';
import '../../../../support/pixels/style_of.dart';
import '../../../../support/pump/pump_categories_panel.dart';

Category _category(String id, String name) {
  return Category(id: id, name: name, color: CategoryColor.blue);
}

final List<Category> _two = [_category('a', 'Casa'), _category('b', 'Horta')];

Future<List<String>> _pump(
  WidgetTester tester, {
  Future<bool> Function(String id)? ask,
  Tone tone = Tone.dark,
}) async {
  final log = <String>[];
  await pumpCategoriesPanel(
    tester,
    loggedCategoriesPanel(_two, log: log, ask: ask),
    tone: tone,
  );
  return log;
}

Future<void> _click(WidgetTester tester, Finder part) async {
  await clickOn(tester, part);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'the question shows only when it is known whether the category is '
    'used',
    (tester) async {
      final used = Completer<bool>();
      final log = await _pump(tester, ask: (_) => used.future);

      await _click(tester, rowPart('a', 'delete'));
      final before = panelPart('question').evaluate().length;
      used.complete(false);
      await tester.pumpAndSettle();

      expect(log, ['ask a']);
      expect(before, 0);
      expect(rowPart('a', 'question'), findsOne);
      expect(rowPart('a', 'color:0'), findsNothing);
      expect(rowPart('a', 'delete'), findsNothing);
    },
  );

  testWidgets('`manter` closes the question and deletes nothing', (
    tester,
  ) async {
    final log = await _pump(tester);
    await _click(tester, rowPart('a', 'delete'));

    await _click(tester, rowPart('a', 'keep'));

    expect(log, ['ask a']);
    expect(panelPart('question'), findsNothing);
    expect(rowPart('a', 'delete'), findsOne);
  });

  testWidgets('asking about another line closes the question of the first', (
    tester,
  ) async {
    await _pump(tester);
    await _click(tester, rowPart('a', 'delete'));

    await _click(tester, rowPart('b', 'delete'));

    expect(panelPart('question'), findsOne);
    expect(rowPart('b', 'question'), findsOne);
  });

  for (final tone in Tone.values) {
    testWidgets('without the mouse, `manter` looks like any button at rest, '
        'in ${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await _pump(tester, tone: tone);
      final mouse = await addMouse(tester);
      final delete = tester.getCenter(rowPart('a', 'delete'));
      await mouse.moveTo(delete);
      await mouse.down(delete);
      await mouse.up();
      await tester.pumpAndSettle();

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      final keep = rowPart('a', 'keep');
      expect(groundOf(tester, keep), isNull);
      expect(borderOf(tester, keep), colors.line2);
      expect(styleOf(tester, 'manter')?.color, colors.fg);
    });
  }
}
