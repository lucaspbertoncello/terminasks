import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

import '../database/refused_writes.dart';
import '../database/sample_rows.dart';
import '../look/notes_scene.dart';
import '../pump/pump_day.dart';
import '../pump/pump_folder_naming.dart';
import '../pump/pump_notes.dart';

/// The field of the name in the panel, and not the search of the board.
final Finder panelNameField = find.descendant(
  of: notesPanel,
  matching: nameField,
);

/// What is in that field.
TextEditingController panelNameText(WidgetTester tester) {
  return tester.widget<EditableText>(panelNameField).controller;
}

/// Presses [key], and lets what it opened or closed take the focus and the
/// database answer.
Future<void> pressAndWait(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await waitForDatabase(tester);
}

/// Lets the database answer what a click asked.
Future<void> waitForWrite(WidgetTester tester) async {
  await tester.pump();
  await waitForDatabase(tester);
}

/// Every row of [table] of the database of the app.
Future<List<SampleRow>> savedRows(WidgetTester tester, String table) async {
  final database = tester.container().read(appDatabaseProvider);
  return await tester.runAsync(() => rowsOf(database, table)) ?? const [];
}

/// Does [write] on the database of the app, out of the clock of the test.
Future<void> onDatabase(
  WidgetTester tester,
  Future<void> Function(AppDatabase database) write,
) async {
  final database = tester.container().read(appDatabaseProvider);
  await tester.runAsync(() => write(database));
}

/// Makes the database of the app refuse whatever would change [table].
Future<void> refuse(WidgetTester tester, String table) {
  return onDatabase(tester, (database) => refuseWrites(database, table));
}

/// Holds the queue of what is saved: nothing that is asked from now on is
/// written before what this gives is completed.
Completer<void> holdWrites(WidgetTester tester) {
  final turn = Completer<void>();
  unawaited(tester.container().read(writeQueueProvider).run(() => turn.future));
  return turn;
}

/// A book that the screen only gets when the test sends it, which starts with
/// the one of the scene.
StreamController<NoteBook> heldBook() {
  final books = StreamController<NoteBook>();
  addTearDown(() => unawaited(books.close()));
  books.add(notesScene().book);
  return books;
}

/// The [books] in the place of what is read from the database.
Override bookFrom(StreamController<NoteBook> books) {
  return savedBookProvider.overrideWith((_) => books.stream);
}

/// The book of the scene with the folder [id] called [name], new or renamed.
NoteBook sceneWithFolder(String id, String name) {
  final book = notesScene().book;
  final createdAt = book.findFolder(id)?.createdAt ?? DateTime(2026, 12, 24);
  return NoteBook(
    folders: [
      for (final folder in book.folders)
        if (folder.id != id) folder,
      NoteFolder(id: id, name: name, createdAt: createdAt),
    ],
    notes: <Note>[
      for (final folder in book.folders) ...book.notesOf(folder.id),
      ...book.loose,
    ],
  );
}
