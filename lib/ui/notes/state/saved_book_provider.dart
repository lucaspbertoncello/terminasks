import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';

/// The folders and the notes that are saved, now and after each change.
final StreamProvider<NoteBook> savedBookProvider = StreamProvider(
  (ref) => ref.watch(notesRepositoryProvider).watchBook(),
);
