import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/new_note.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_notes.dart';

void main() {
  test('the note of a task is born as today', () {
    final entries = oracleEntries(oracleNoteRules('fromTask'));
    expect(entries, hasLength(3));
    for (final entry in entries) {
      final note = NewNote.ofTask(
        id: 'n1',
        title: entry['title'] as String,
        description: entry['description'] as String,
      );

      expect(note.id, 'n1');
      expect(note.title, entry['title']);
      expect(note.body, entry['body']);
    }
  });

  test('a long title is cut in the name, and whole in the first line', () {
    final title = 'a' * 90;

    final note = NewNote.ofTask(id: 'n1', title: title, description: '');

    expect(note.title, 'a' * 60);
    expect(note.body, '\$ $title\n');
  });

  test('a note with nothing has no title and no text', () {
    final note = NewNote(id: 'n1');

    expect(note.title, 'sem título');
    expect(note.body, '');
  });

  test('the title is cleaned and the text is not', () {
    final note = NewNote(id: 'n1', title: '  a\n b ', body: '  c\n\n');

    expect(note.title, 'a b');
    expect(note.body, '  c\n\n');
  });

  test('two notes with the same things are equal', () {
    final note = NewNote(id: 'n1', title: 'a', body: 'b');

    expect(note, NewNote(id: 'n1', title: ' a ', body: 'b'));
    expect(note.hashCode, NewNote(id: 'n1', title: 'a', body: 'b').hashCode);
    for (final other in [
      NewNote(id: 'n2', title: 'a', body: 'b'),
      NewNote(id: 'n1', title: 'c', body: 'b'),
      NewNote(id: 'n1', title: 'a', body: 'c'),
    ]) {
      expect(note, isNot(other));
    }
  });
}
