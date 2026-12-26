import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

/// The folders and the notes as the screen shows them: the saved ones, with the
/// titles that were written since.
///
/// A failure comes without a book. Who has to go on with the last one reads the
/// [lastBookProvider].
final Provider<AsyncValue<NoteBook>> noteBookProvider = Provider((ref) {
  final titled = ref.watch(lastBookProvider);
  return ref.watch(savedBookProvider).whenData((saved) => titled ?? saved);
});
