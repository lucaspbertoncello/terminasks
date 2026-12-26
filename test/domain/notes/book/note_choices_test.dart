import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_choices.dart';

import '../../../support/look/today_scene.dart';

void main() {
  test('the loose notes come first, and then the notes of each folder, with '
      'its name', () {
    final choices = noteChoices(todayScene().book);

    expect(
      [for (final choice in choices) (choice.folder, choice.title)],
      [
        (null, 'ideias de presente'),
        (null, 'receitas da ceia, com a conta de quantas pessoas vêm'),
        ('casa', 'mudança'),
        ('casa', 'tintas da sala'),
        ('viagem de julho', 'mala'),
        ('viagem de julho', 'roteiro'),
      ],
    );
    expect(choices.first.id, 'gifts');
  });

  test('a book without notes, with its folders, has no choice', () {
    expect(noteChoices(NoteBook.empty), isEmpty);
  });

  for (final (name, note, counts) in [
    ('that the book has', (id: 'gifts', isNew: false), true),
    ('that the book does not have', (id: 'gone', isNew: false), false),
    ('still to be created', (id: 'drawn', isNew: true), true),
  ]) {
    test('a note $name ${counts ? 'counts' : 'counts as none'}', () {
      expect(noteIn(todayScene().book, note), counts ? note : isNull);
    });
  }
}
