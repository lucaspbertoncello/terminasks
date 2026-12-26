import 'package:flutter_test/flutter_test.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/title/title_lines_of.dart';

// Titles that two ways of breaking leave as even as can be: today's app takes
// the one that its browser rounds to the least.
void main() {
  final today = readOracleFile('title_ties.json') as Map<String, Object?>;

  for (final entry in oracleEntries(today['ties'])) {
    final font = entry['font'] as String;
    final text = entry['text'] as String;
    final size = (entry['size'] as num).toDouble();
    final ratio = (entry['ratio'] as num).toDouble();
    final width = (entry['width'] as num).toDouble();
    final place = '$width px, $font at $size px, scale $ratio';

    test('"$text" in $place', () {
      final lines = titleLinesOf(
        text,
        width: width,
        letter: (entry['letter'] as num) * size,
        letterSize: size,
        pixelRatio: ratio,
      );

      expect(lines, entry['lines']);
    });
  }
}
