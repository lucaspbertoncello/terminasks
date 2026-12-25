import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/note_name.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_notes.dart';

void main() {
  test('the names are cleaned as today, but for a space left at the end', () {
    final entries = oracleEntries(oracleNoteRules('cleaned'));
    expect(entries, hasLength(7));
    for (final entry in entries) {
      final typed = entry['typed'] as String;
      final name = cleanNoteName(typed, whenEmpty: entry['fallback'] as String);
      // Today one of them ends in a space, left by the cut.
      final today = entry['name'] as String;
      expect(name, today.replaceFirst(RegExp(r' $'), ''), reason: typed);
    }
  });

  test('a cut that falls on a space leaves no space at the end', () {
    final name = cleanNoteName('${'x' * 59} yz', whenEmpty: untitledNote);

    expect(name, 'x' * 59);
  });

  for (final (name, typed, expected) in const [
    ('line breaks and tabs are spaces', '\ta\r\nb\tc\n', 'a b c'),
    ('a character that only trim takes stays', '\u0085a', '\u0085a'),
  ]) {
    test(name, () {
      expect(cleanNoteName(typed, whenEmpty: untitledNote), expected);
    });
  }

  test('a folder left with no name keeps the one it had', () {
    expect(cleanNoteName('  \n ', whenEmpty: 'casa'), 'casa');
  });

  test('a name has at most 60 letters, with no emoji in half', () {
    final name = cleanNoteName('${'a' * 59}😀', whenEmpty: untitledNote);

    expect(name, 'a' * 59);
    expect(maxNoteNameLength, 60);
  });

  test('the names of what has none', () {
    expect(untitledNote, 'sem título');
    expect(unnamedFolder, 'pasta');
  });
}
