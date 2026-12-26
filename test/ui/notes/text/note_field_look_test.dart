import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../../support/input/write_in_note.dart';
import '../../../support/look/notes_scene.dart';
import '../../../support/look/text_look.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_note_field.dart';
import '../../../support/pump/pump_note_page.dart';

void main() {
  final scene = notesScene();

  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    for (final (state, body) in [
      ('noteEditing', scene.bodies['moving']!),
      ('noteLongEditing', scene.long),
    ]) {
      testWidgets('the text is as today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = await pumpNotePageLook(
          tester,
          state,
          tone: tone,
          page: notePageOf(
            text: ProviderScope(child: writingOf(writtenNote(body))),
          ),
        );

        expect(textDifferences(tester, look, tone: tone), isEmpty);
      });
    }

    testWidgets('a done line is crossed on the row of today, in 60% of its '
        'color, and its box is not, in ${tone.code}', (tester) async {
      final note = await pumpNoteField(tester, '[x] a b', tone: tone);
      note.focus.unfocus();
      await tester.pump();

      final photo = await capturePixels(tester);
      final struck = Color.lerp(colors.bg1, colors.fg3, 0.6)!;
      // The spaces after the mark and after the a, at the corner (18, 16).
      for (final x in [49, 67]) {
        final column = photo.column(x).take(48).toList();
        expect(
          [
            for (final (row, color) in column.indexed)
              if (color != column.first) row,
          ],
          [27],
        );
        expect(isCloseColor(column[27], struck, 2), isTrue);
      }
      // The middle of the box, between its two sides.
      expect(photo.at(29, 27), isNot(struck));
    });

    testWidgets('the word of a link has a line of 1 px three rows under its '
        'letters, and its brackets and its arrow have none, in ${tone.code}', (
      tester,
    ) async {
      final note = await pumpNoteField(
        tester,
        '[a gg](https://example.com)',
        tone: tone,
      );
      note.focus.unfocus();
      await tester.pump();

      final photo = await capturePixels(tester);
      final line = Color.lerp(colors.bg1, colors.accent, 0.55)!;
      expect(shownInNote(tester), '[a gg]↗');
      for (var x = 27; x < 45; x++) {
        expect(isCloseColor(photo.at(x, 36), line, 2), isTrue, reason: '$x');
        expect(photo.at(x, 35), colors.bg1, reason: '$x');
        expect(photo.at(x, 37), colors.bg1, reason: '$x');
      }
      for (final x in [26, 63, 71, 73, 80]) {
        expect(photo.at(x, 36), colors.bg1, reason: '$x');
      }
      // The arrow is in the cell after the bracket.
      final inked = [
        for (var x = 72; x < 81; x++)
          if (photo.column(x).take(48).any((color) => color != colors.bg1)) x,
      ];
      expect(inked, isNotEmpty);
    });

    testWidgets('the cursor is clay, and what is selected has its ground, in '
        '${tone.code}', (tester) async {
      final note = await pumpNoteField(tester, 'a b', tone: tone);
      note.text.selection = const TextSelection(baseOffset: 0, extentOffset: 3);
      await tester.pump();

      final photo = await capturePixels(tester);
      final field = tester.widget<EditableText>(noteField);
      expect(field.cursorColor, colors.accent);
      final theme = TerminalTheme.of(tester.element(noteField));
      expect(field.selectionColor, theme.tints.selection);
      // The middle of the space.
      expect(isCloseColor(photo.at(31, 28), colors.bg1, 0), isFalse);
      expect(photo.at(60, 28), colors.bg1);
    });
  }

  testWidgets('the hint has the five lines of today, in the third ink', (
    tester,
  ) async {
    await pumpNoteField(tester, '');

    final hint = find.text(
      '\$ um tópico\n'
      '- um item\n'
      '[ ] algo a fazer\n'
      '# um comentário\n'
      '[uma palavra](https://link)',
    );
    expect(hint, findsOneWidget);
    expect(tester.widget<Text>(hint).style?.color, clayPalette(Tone.dark).fg3);
    expect(tester.getTopLeft(hint), const Offset(18, 16));
    expect(tester.getSize(hint).height, 120);
  });

  testWidgets('every line is 24 px high: with an arrow, with an emoji and '
      'without a letter', (tester) async {
    final note = await pumpNoteField(
      tester,
      'a\n[b](https://example.com)\n😀\n\n↗\nfim',
    );

    final field = tester.state<EditableTextState>(noteField).renderEditable;
    final starts = [0, 2, 7, 10, 11, 13];
    expect(note.text.text, hasLength(16));
    expect(field.size.height, 6 * 24);
    for (final (line, start) in starts.indexed) {
      final caret = field.getLocalRectForCaret(TextPosition(offset: start));
      expect(caret.center.dy, moreOrLessEquals(24.0 * line + 12, epsilon: 1));
    }
  });
}
