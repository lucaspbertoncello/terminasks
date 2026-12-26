import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';

/// The text of a note, by its id, or null when the note is gone. What was
/// written and is not saved yet comes before what is in the database.
///
/// It is read each time the note opens, and not again while it is open: from
/// then on, the page has the text.
final noteTextProvider = FutureProvider.autoDispose.family<String?, String>((
  ref,
  id,
) {
  // Read, and not watched: a change of the open note comes from its own page.
  final written = ref.read(noteWritesProvider.notifier).waiting(id)?.body;
  return written ?? ref.watch(notesRepositoryProvider).textOf(id);
});
