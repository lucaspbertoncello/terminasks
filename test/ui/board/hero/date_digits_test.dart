import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/hero/date_digits.dart';
import 'package:terminasks/ui/board/hero/digit_shapes.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_themed.dart';

const Color _ground = Color(0xFF000000);
final Color _accent = clayPalette(Tone.dark).accent;

void main() {
  testWidgets('one digit takes the 100.5 x 63.5 of two', (tester) async {
    for (final day in [24, 7]) {
      await _pump(tester, day);

      expect(tester.getSize(find.byType(DateDigits)), const Size(100.5, 63.5));
    }
  });

  testWidgets('a day of one digit has a zero in front', (tester) async {
    await _pump(tester, 7);
    final pixels = await capturePixels(tester);

    _expectDigit(pixels, place: 0, digit: 0);
    _expectDigit(pixels, place: 1, digit: 7);
  });

  testWidgets('the four letters cut their corner of the cell', (tester) async {
    // The second digit of the day 10 is a zero, which has the four of them:
    // it starts at 55.5, and its last cell at 92.5 from the left and 55.5 from
    // the top.
    await _pump(tester, 10);
    final pixels = await capturePixels(tester);
    Color at(int x, int y) => pixels.column(x)[y];

    for (final (name, cut, kept) in [
      ('r', (56, 1), (62, 6)),
      ('q', (99, 1), (94, 6)),
      ('L', (56, 62), (62, 57)),
      ('J', (99, 62), (94, 57)),
    ]) {
      expect(at(cut.$1, cut.$2), _ground, reason: 'cut of $name');
      expect(at(kept.$1, kept.$2), _accent, reason: 'body of $name');
    }
  });

  testWidgets('another day draws it again', (tester) async {
    await _pump(tester, 11);
    final before = (await capturePixels(tester)).column(2);

    await _pump(tester, 41);

    expect((await capturePixels(tester)).column(2), isNot(before));
  });
}

/// Looks at the middle of each full and each empty cell of the digit in
/// [place], which is to be [digit]. A cut cell is half ink there, so it is left
/// to the test of the cuts.
void _expectDigit(
  ScreenPixels pixels, {
  required int place,
  required int digit,
}) {
  const step = digitCell + digitGap;
  for (final (row, codes) in digitRows[digit].indexed) {
    final y = (row * step + digitCell / 2).floor();
    for (final (column, color) in [
      for (var column = 0; column < codes.length; column++)
        if (codes[column] == '#')
          (column, _accent)
        else if (codes[column] == '.')
          (column, _ground),
    ]) {
      // A digit starts six cells after the one before it.
      final x = ((place * 6 + column) * step + digitCell / 2).floor();
      expect(
        pixels.column(x)[y],
        color,
        reason: 'digit $place, row $row, column $column',
      );
    }
  }
}

Future<void> _pump(WidgetTester tester, int day) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        key: capturedKey,
        child: ColoredBox(color: _ground, child: DateDigits(day)),
      ),
    ),
  );
}
