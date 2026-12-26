import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

/// The last book that was read, with the titles that were written since. Null
/// until the first one comes.
///
/// It stays when the notes cannot be read again: the open note does not leave
/// the screen for that.
final Provider<NoteBook?> lastBookProvider = Provider((ref) {
  final titles = ref.watch(noteWritesProvider.select((it) => it.titles));
  final saved = ref.watch(savedBookProvider.select((it) => it.value));
  return saved?.withTitles(titles);
});
