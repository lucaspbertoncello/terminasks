import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/reading_lines.dart';

import '../../../support/notes/note_lines_json.dart';
import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

void main() {
  test('a note is read as today', () {
    final entries = oracleEntries(oracleNoteRules('reading'));
    expect(entries, hasLength(20));
    for (final entry in entries) {
      final body = entry['body'] as String;

      expect(
        noteLinesJson(readingLines(body)),
        todayNoteLines(entry['lines']),
        reason: body,
      );
    }
  });

  test('the parts of a line are the line, with the word for the link', () {
    final lines = readingLines(
      '  [x]  a [b](https://b.example.com) \n\t// https://c.example.com/d \n',
    );

    expect(
      [for (final line in lines) line.parts.map((part) => part.text).join()],
      ['  [x]  a b ', '\t// c.example.com ', ''],
    );
  });
}
