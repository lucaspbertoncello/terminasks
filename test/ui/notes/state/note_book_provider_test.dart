import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/state/note_book_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

import '../../../support/look/notes_scene.dart';
import '../../../support/notes/note_writes_scene.dart';

/// Every book that the screen gets from now on, the first one too.
Future<List<NoteBook>> _follow(NoteWritesScene scene) async {
  final books = <NoteBook>[];
  scene.container.listen(noteBookProvider, (_, book) {
    if (book.value case final book?) {
      books.add(book);
    }
  }, fireImmediately: true);
  await scene.wait(0);
  return books;
}

List<String> _looseTitles(NoteBook book) {
  return [for (final note in book.loose) note.title];
}

void main() {
  testWidgets('it loads, and is the saved book while nothing is written', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);

    expect(scene.container.read(noteBookProvider).isLoading, isTrue);

    final books = await _follow(scene);
    expect(books, [scene.container.read(savedBookProvider).value]);
    expect(books.single.find('gifts')?.title, 'ideias de presente');
  });

  testWidgets('a book that cannot be read is a failure', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    final database = scene.container.read(appDatabaseProvider);
    await tester.runAsync(
      () => database.customStatement('ALTER TABLE notes RENAME TO lost'),
    );

    await _follow(scene);

    expect(scene.container.read(noteBookProvider), isA<AsyncError<NoteBook>>());
  });

  testWidgets('a title enters it as it is written, cleaned and in its place', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    final books = await _follow(scene);
    final recipes = notesScene().book.find('recipes')?.title;

    scene.writes.change('gifts', title: ' vinho  e  queijo ');
    await scene.wait(0);
    expect(_looseTitles(books.last), [recipes, 'vinho e queijo']);

    scene.writes.change('gifts', title: '');
    await scene.wait(0);
    expect(_looseTitles(books.last), [recipes, 'sem título']);
    expect(scene.notes.written, isEmpty);
  });

  testWidgets('no book goes back to the old title while the new one is saved', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    final books = await _follow(scene);
    books.clear();

    scene.writes.change('gifts', title: 'presentes');
    for (var step = 0; step < 100; step++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    await scene.wait(0);

    expect((await scene.saved('gifts')).title, 'presentes');
    expect(books, isNotEmpty);
    expect(
      {for (final book in books) book.find('gifts')?.title},
      {'presentes'},
    );
  });

  testWidgets('a deleted note does not go back to its old title as it leaves', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    final books = await _follow(scene);
    scene.writes.change('gifts', title: 'presentes');
    await scene.wait(0);

    scene.writes.forget('gifts');
    await scene.wait(0);

    expect(books.last.find('gifts')?.title, 'presentes');
  });

  testWidgets('a letter of the text does not give another book', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    final books = await _follow(scene);

    scene.writes.change('gifts', body: 'um');
    await scene.wait(0);

    expect(books, hasLength(1));
  });
}
