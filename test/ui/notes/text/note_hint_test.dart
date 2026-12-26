import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/look_differences.dart';
import '../../../support/look/shown_lines.dart';
import '../../../support/pump/pump_note_page.dart';
import '../../../support/pump/pump_note_reading.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('an empty note says so in two lines, as today, in '
        '${tone.code}', (tester) async {
      final look = await pumpNotePageLook(
        tester,
        'noteHint',
        tone: tone,
        page: notePageOf(id: 'packing', text: readingOf('')),
      );

      // Of the two lines, the file only has the box around both.
      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: (path) => path != 'hint',
      );
      expect(differences, isEmpty);

      final hint = shownTexts(tester).single;
      final [first, second] = shownLines(hint);
      expect(first.text, 'vazia. clique aqui ou aperte enter para ');
      expect(second.text, 'escrever.');
      expect(
        first.place.topLeft,
        offsetMoreOrLessEquals(const Offset(1459, 157.5), epsilon: 1),
      );
      expect(second.place.topLeft, first.place.topLeft + const Offset(0, 24));
      final style = hint.text.style!;
      expect(style.color, clayPalette(tone).fg3);
      expect(style.fontSize, 15);
      expect(style.fontWeight, FontWeight.w400);
    });
  }

  testWidgets('a note with nothing but spaces is empty too', (tester) async {
    await pumpNoteReading(tester, '  \n ');

    expect(shownTexts(tester).single.text.toPlainText(), startsWith('vazia.'));
  });

  testWidgets('a click on it, or on the void under it, writes at the end', (
    tester,
  ) async {
    final calls = ReadingCalls();
    await pumpNoteReading(tester, '', calls: calls);

    await tester.tapAt(letterAt(tester, 0, 3), kind: PointerDeviceKind.mouse);
    await tester.tapAt(const Offset(60, 400), kind: PointerDeviceKind.mouse);

    expect(calls.edited, [null, null]);
  });
}
