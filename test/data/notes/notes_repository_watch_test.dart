import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/notes/notes_repository.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/domain/notes/new_note.dart';

import '../../support/database/recorded_reads.dart';
import '../../support/database/sample_rows.dart';

NoteFolder _folder({String name = 'casa'}) {
  return NoteFolder(id: 'f1', name: name, createdAt: savedMoment);
}

Note _note({String title = 'mudança', String? folderId, DateTime? changedAt}) {
  return Note(
    id: 'n1',
    title: title,
    folderId: folderId,
    createdAt: savedMoment,
    changedAt: changedAt ?? savedMoment,
  );
}

void main() {
  late AppDatabase database;
  late NotesRepository notes;
  late RecordedReads reads;
  late DateTime now;

  setUp(() {
    reads = RecordedReads();
    database = AppDatabase(NativeDatabase.memory().interceptWith(reads));
    addTearDown(database.close);
    now = savedMoment;
    notes = NotesRepository(database, now: () => now);
  });

  /// Each book that is told, one for each call.
  Future<NoteBook> Function() follow() {
    final books = StreamIterator(notes.watchBook());
    addTearDown(books.cancel);
    return () async {
      expect(await books.moveNext(), isTrue);
      return books.current;
    };
  }

  test('tells the book again after each change of a folder', () async {
    final next = follow();
    expect(await next(), NoteBook.empty);

    await notes.addFolder(id: 'f1', name: 'casa');
    expect(await next(), NoteBook(folders: [_folder()], notes: []));

    await notes.renameFolder('f1', name: 'sítio');
    final renamed = _folder(name: 'sítio');
    expect(await next(), NoteBook(folders: [renamed], notes: []));

    await notes.deleteFolder('f1');
    expect(await next(), NoteBook.empty);
  });

  test('tells the book again after each change of a note', () async {
    await notes.addFolder(id: 'f1', name: 'casa');
    final next = follow();
    NoteBook bookWith(Note note) {
      return NoteBook(folders: [_folder()], notes: [note]);
    }

    expect(await next(), NoteBook(folders: [_folder()], notes: []));

    final note = NewNote(id: 'n1', title: 'mudança', body: 'caixas');
    await notes.add(note, folderId: 'f1');
    expect(await next(), bookWith(_note(folderId: 'f1')));

    now = laterMoment;
    await notes.write('n1', title: 'sala');
    final written = _note(
      title: 'sala',
      folderId: 'f1',
      changedAt: laterMoment,
    );
    expect(await next(), bookWith(written));

    await notes.move('n1', folderId: null);
    expect(
      await next(),
      bookWith(_note(title: 'sala', changedAt: laterMoment)),
    );

    await notes.delete('n1');
    expect(await next(), NoteBook(folders: [_folder()], notes: []));
  });

  test('reads the folders and then the notes, never their texts', () async {
    await notes.addFolder(id: 'f1', name: 'casa');
    await notes.add(
      NewNote(id: 'n1', body: 'caixas'),
      folderId: 'f1',
    );
    reads.all.clear();

    await notes.watchBook().first;

    final statements = [for (final read in reads.all) read.statement];
    final folders = statements.indexWhere(
      (statement) => statement.contains('FROM "note_folders"'),
    );
    final ofNotes = statements.where(
      (statement) => statement.contains('FROM "notes"'),
    );
    expect(folders, isNot(-1));
    expect(ofNotes, isNotEmpty);
    expect(folders, lessThan(statements.indexOf(ofNotes.first)));
    expect(
      ofNotes,
      everyElement(isNot(anyOf(contains('body'), contains('*')))),
    );
    final columns = [
      for (final read in reads.all)
        for (final row in read.rows) ...row.keys,
    ];
    expect(columns, isNot(contains(matches(r'(^|\.)body$'))));
  });
}
