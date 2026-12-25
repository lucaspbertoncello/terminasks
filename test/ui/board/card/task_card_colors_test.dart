import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/written_pieces.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/standing_tasks.dart';

final _colors = clayPalette(Tone.dark);

void main() {
  for (final (name, task, mark, color, hovered) in [
    ('an open task', openTask, '[ ]', _colors.fg3, _colors.fg),
    ('a task that is over', overTask, '[!]', _colors.red, _colors.red),
    ('a late task', lateTask, '[!]', _colors.red, _colors.red),
    ('a skipped task', skippedTask, '[-]', _colors.fg3, _colors.fg3),
    ('a done task', doneTask, '[x]', _colors.green, _colors.green),
  ]) {
    testWidgets('the box of $name has its color, also under the mouse', (
      tester,
    ) async {
      await pumpCards(tester, [testCard(task)]);
      expect(styleOf(tester, mark)!.color, color);

      await (await addMouse(tester))
          .moveTo(tester.getCenter(cardPart('t1', 'box')));
      await tester.pumpAndSettle();

      expect(styleOf(tester, mark)!.color, hovered);
    });
  }

  for (final (name, task, title, description) in [
    ('an open task', openTask, _colors.fg, _colors.fg2),
    ('a task that is over', overTask, _colors.fg, _colors.fg2),
    ('a late task', lateTask, _colors.fg, _colors.fg2),
    ('a skipped task', skippedTask, _colors.fg2, _colors.fg2),
    ('a done task', doneTask, _colors.fg3, _colors.fg3),
  ]) {
    testWidgets('the title and the description of $name have their colors', (
      tester,
    ) async {
      await pumpCards(tester, [testCard(task)]);

      final style = tester.widget<TitleText>(find.byType(TitleText)).style;
      expect(style.color, title);
      expect(writtenPieces(tester, cardPart('t1', 'description')), [
        ('// ', _colors.fg3, FontWeight.w400),
        ('Só as da varanda.', description, FontWeight.w400),
      ]);
    });
  }

  testWidgets('only the title of a done task has a line across it', (
    tester,
  ) async {
    TextStyle style() {
      return tester.widget<TitleText>(find.byType(TitleText)).style;
    }

    await pumpCards(tester, [testCard(openTask)]);
    expect(style().decoration, isNot(TextDecoration.lineThrough));

    await pumpCards(tester, [testCard(doneTask)]);
    expect(style().decoration, TextDecoration.lineThrough);
    expect(
      style().decorationColor,
      TerminalTints(_colors, Tone.dark).struckLine,
    );
  });

  testWidgets('the card has corners of 6', (tester) async {
    await pumpCards(tester, [testCard(openTask)]);

    expect(_decoration(tester).borderRadius, BorderRadius.circular(6));
  });

  testWidgets('the ground and the border light up in 140 ms, also with the '
      'mouse on a button', (tester) async {
    await pumpCards(tester, [testCard(openTask)]);
    expect(_frame(tester), (_colors.bg2, _colors.line));
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(cardPart('t1', 'title')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(_frame(tester), isNot((_colors.bg3, _colors.line2)));
    await tester.pump(const Duration(milliseconds: 21));
    expect(_frame(tester), (_colors.bg3, _colors.line2));

    for (final part in ['box', 'move']) {
      await mouse.moveTo(tester.getCenter(cardPart('t1', part)));
      await tester.pumpAndSettle();
      expect(_frame(tester), (_colors.bg3, _colors.line2));
    }

    await mouse.moveTo(const Offset(900, 600));
    await tester.pumpAndSettle();
    expect(_frame(tester), (_colors.bg2, _colors.line));
  });

  testWidgets('with reduced motion the card and its box light up at once', (
    tester,
  ) async {
    await pumpCards(tester, [testCard(openTask)], isMotionReduced: true);

    await (await addMouse(tester))
        .moveTo(tester.getCenter(cardPart('t1', 'box')));
    await tester.pump();

    expect(_frame(tester), (_colors.bg3, _colors.line2));
    expect(styleOf(tester, '[ ]')!.color, _colors.fg);
  });
}

/// The ground and the border of the card.
(Color?, Color) _frame(WidgetTester tester) {
  final decoration = _decoration(tester);
  return (decoration.color, (decoration.border! as Border).top.color);
}

BoxDecoration _decoration(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(of: cardPart('t1'), matching: find.byType(DecoratedBox))
        .first,
  );
  return box.decoration as BoxDecoration;
}
