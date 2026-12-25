import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/note_line_head.dart';
import 'package:terminasks/domain/notes/lines/note_line_kind.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

void main() {
  test('each line is of the kind that it is today', () {
    final entries = oracleEntries(oracleNoteRules('kinds'));
    expect(entries, hasLength(31));
    for (final entry in entries) {
      final line = entry['line'] as String;
      final kind = NoteLineKind.values.byName(entry['kind'] as String);

      expect(noteLineHead(line).kind, kind, reason: line);
    }
  });

  for (final (line, kind, indent, markLength) in const [
    ('  - copos', NoteLineKind.item, 2, 1),
    ('\t\t[ ] ver', NoteLineKind.box, 2, 3),
    (r'$ casa', NoteLineKind.topic, 0, 1),
    ('[x] ok', NoteLineKind.done, 0, 3),
    ('// ver', NoteLineKind.aside, 0, 2),
    ('# ver', NoteLineKind.aside, 0, 1),
    ('-item', NoteLineKind.text, 0, 0),
    (r'$5', NoteLineKind.text, 0, 0),
    ('  texto', NoteLineKind.text, 0, 0),
  ]) {
    test('the head of ${line.trim()} has $indent and $markLength', () {
      final head = noteLineHead(line);

      expect(head, (kind: kind, indent: indent, markLength: markLength));
    });
  }

  test('a character that only trim takes is no indent', () {
    expect(noteLineHead('\u0085- a').kind, NoteLineKind.text);
  });

  test('a tab after a mark is a space', () {
    for (final (line, kind, markLength) in const [
      ('-\ta', NoteLineKind.item, 1),
      ('\$\ta', NoteLineKind.topic, 1),
      ('[ ]\ta', NoteLineKind.box, 3),
      ('[x]\ta', NoteLineKind.done, 3),
      ('#\ta', NoteLineKind.aside, 1),
      ('//\ta', NoteLineKind.aside, 2),
    ]) {
      final head = noteLineHead(line);

      expect(head, (kind: kind, indent: 0, markLength: markLength));
    }
  });
}
