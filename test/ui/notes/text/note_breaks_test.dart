import 'package:flutter_test/flutter_test.dart';

import '../../../support/look/shown_lines.dart';
import '../../../support/oracle/oracle_file.dart';
import '../../../support/pump/pump_note_reading.dart';

// The room of a line, between 18 px and the bar.
const double _left = 18;
const double _width = 432;

/// Where Flutter breaks a line and a browser does not, by the number of the case
/// in the file: the lines it gives.
const Map<int, List<String>> _brokenElsewhere = {
  // A browser first takes a word that fills a line to a new one.
  9: [
    'curta bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
    'bbbbbbbbbbbbbbbbbb fim',
  ],
  // A browser breaks after a hyphen between numbers.
  24: [
    'número 1.000.000.000.000,00 e 12:34:56 e ',
    '2026-12-24T14:36:00-03:00 no fim da linha',
  ],
};

/// The lines of the case with emojis in a test, which has no font for them: they
/// are narrower than on any screen, and one more word fits in the first line.
const Map<int, List<String>> _brokenInTests = {
  23: [
    '😀 carinha no começo e 👨‍👩‍👧 família no meio de uma ',
    'frase que passa bem da linha 🇧🇷 fim',
  ],
};

void main() {
  final file = readOracleFile('note_breaks.json') as Map<String, Object?>;
  final cases = oracleEntries(file['cases']).toList();

  test('every case of the file is here', () {
    expect(cases, hasLength(29));
    expect(file['width'], _width);
  });

  for (final (index, it) in cases.indexed) {
    final text = it['text']! as String;
    final today = ((it['reading'] ?? it['lines'])! as List<Object?>)
        .cast<String>();

    testWidgets('the case $index is broken as today, or where Flutter breaks '
        'it', (tester) async {
      await pumpNoteReading(tester, text);

      final lines = shownLines(shownTexts(tester).single);
      expect([
        for (final line in lines) line.text,
      ], _brokenElsewhere[index] ?? _brokenInTests[index] ?? today);
      for (final (:text, :place) in lines) {
        expect(place.left, greaterThanOrEqualTo(_left), reason: text);
        expect(place.right, lessThanOrEqualTo(_left + _width), reason: text);
      }
    });
  }
}
