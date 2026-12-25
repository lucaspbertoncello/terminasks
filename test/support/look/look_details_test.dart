import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';

import '../pixels/compare_colors.dart';
import 'drawn_part.dart';
import 'look_differences.dart';
import 'pump_and_compare.dart';
import 'pump_look.dart';
import 'today_look.dart';

const String _arrow = 'filter:shift/arrow';
const Color _green = Color(0xFF00FF00);

void main() {
  final look = TodayLook.read('board');

  group('the arrow of a list', () {
    final ink = look.parts[_arrow]!.inkIn(Tone.dark)!;

    Widget arrow({Widget? child}) {
      return KeyedSubtree(
        key: const ValueKey('filter:shift'),
        child: SizedBox(
          key: const ValueKey('arrow'),
          width: 7.16,
          height: 20,
          child: child,
        ),
      );
    }

    for (final (name, child, expected) in [
      (
        'is drawn, in the color of today',
        TerminalGlyph(TerminalGlyphShape.expand, color: ink),
        <Object>[],
      ),
      (
        'differs in another color',
        const TerminalGlyph(TerminalGlyphShape.expand, color: _green),
        ['$_arrow: ink is #00FF00, not ${colorCode(ink)}'],
      ),
      (
        'differs as another drawing',
        TerminalGlyph(TerminalGlyphShape.check, color: ink),
        [contains('$_arrow: text is "✓", not "▾"')],
      ),
      ('is missed', null, ['$_arrow: text is "", not "▾"']),
    ]) {
      testWidgets(name, (tester) async {
        final differences = await pumpAndCompare(
          tester,
          look,
          arrow(child: child),
          at: _arrow,
          covers: {_arrow},
        );

        expect(differences, expected);
      });
    }

    testWidgets('is never written', (tester) async {
      final differences = await pumpAndCompare(
        tester,
        look,
        arrow(child: const Text('▾')),
        at: _arrow,
        covers: {_arrow},
      );

      expect(differences, [contains('"▾" is written, not drawn')]);
    });
  });

  group('the slack', () {
    const card = 'card:essay';
    const title = 'card:essay/title';

    for (final shift in const [Offset(1, 1), Offset(-1, -1)]) {
      testWidgets('takes a part $shift away', (tester) async {
        final differences = await pumpAndCompare(
          tester,
          look,
          DrawnPart(look, card, inside: [DrawnPart(look, title)]),
          at: card,
          covers: {card, title},
          shift: shift,
        );

        expect(differences, isEmpty);
      });
    }

    for (final (ground, ink, matcher) in const [
      (Color(0xFF2E2D2A), Color(0xFFF4F2EB), <String>[]),
      (
        Color(0xFF2F2A27),
        Color(0xFFF5F3EA),
        [
          '$card: ground at (507, 328) is #2F2A27, not #2B2A27',
          '$title: ink is #F5F3EA, not #F5F3EC',
        ],
      ),
    ]) {
      testWidgets('of the colors, with $ground and $ink', (tester) async {
        final differences = await pumpAndCompare(
          tester,
          look,
          DrawnPart(
            look,
            card,
            ground: ground,
            inside: [DrawnPart(look, title, ink: ink)],
          ),
          at: card,
          covers: {card, title},
        );

        expect(differences, matcher);
      });
    }
  });

  testWidgets('a color measured in one tone only counts in it', (tester) async {
    const card = 'card:playlist';
    final notebook = TodayLook.read('boardNotebook');
    final drawing = DrawnPart(
      notebook,
      card,
      border: const Color(0xFF34332F),
      ground: const Color(0xFF00FF00),
    );

    final differences = await pumpAndCompare(
      tester,
      notebook,
      drawing,
      at: card,
      covers: {card},
    );

    // The point (416, 748) was measured in the light tone only.
    expect(differences, [
      '$card: ground at (415, 748) is #00FF00, not #2B2A27',
    ]);
  });

  testWidgets('the colors are those of the tone', (tester) async {
    const title = 'card:essay/title';
    final differences = await pumpAndCompare(
      tester,
      look,
      KeyedSubtree(
        key: const ValueKey('card:essay'),
        child: DrawnPart(look, title),
      ),
      at: title,
      covers: {title},
      tone: Tone.light,
    );

    expect(differences, ['$title: ink is #F5F3EC, not #1F1E1D']);
  });

  testWidgets('a point that left the screen differs', (tester) async {
    const key = 'todayButton/key';
    await pumpLook(
      tester,
      look,
      KeyedSubtree(
        key: const ValueKey('todayButton'),
        child: DrawnPart(look, key),
      ),
      at: (look.parts[key]?.rect ?? Rect.zero).shift(const Offset(300, 0)),
      tone: Tone.dark,
    );

    final differences = await lookDifferences(
      tester,
      look,
      tone: Tone.dark,
      covers: (path) => path == key,
      shiftOf: (_) => const Offset(300, 0),
    );

    expect(differences, [
      contains('ground at (1994, 20) is off the screen, not #2B2A27'),
    ]);
  });
}
