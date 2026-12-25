import 'package:flutter_test/flutter_test.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/title/title_lines_of.dart';

// How wide a letter is, in pixels: in a card and in a block of the agenda.
const double _cardLetter = 9.6;
const double _blockLetter = 7.8;

void main() {
  final today = readOracleFile('title_breaks.json') as Map<String, Object?>;

  for (final (index, entry) in oracleEntries(today['card']).indexed) {
    final text = entry['text'] as String;
    final width = (entry['width'] as num).toDouble();

    test('card $index: "$text" in $width px', () {
      final lines = titleLinesOf(text, width: width, letter: _cardLetter);

      expect(lines, entry['lines']);
    });
  }

  for (final (index, entry) in oracleEntries(today['block']).indexed) {
    final text = entry['text'] as String;
    final width = (entry['width'] as num).toDouble();
    final maxLines = entry['maxLines'] as int;

    test('block $index: "$text" in $width px, $maxLines lines', () {
      final lines = titleLinesOf(
        text,
        width: width,
        letter: _blockLetter,
        splitsWords: false,
        maxLines: maxLines,
      );

      expect(lines, _blockLines(entry, width));
    });
  }
}

/// The lines of a block, with the ellipsis that the file only tells about.
List<String> _blockLines(Map<String, Object?> entry, double width) {
  final lines = (entry['lines'] as List<Object?>).cast<String>();
  if (entry['isCut'] != true) {
    return lines;
  }
  // The file does not have the width of the letters exactly.
  final room = (width + 0.001) ~/ _blockLetter;
  final last = lines.last;
  final kept = last.length < room ? last : last.substring(0, room - 1);
  return [...lines.take(lines.length - 1), '$kept…'];
}
