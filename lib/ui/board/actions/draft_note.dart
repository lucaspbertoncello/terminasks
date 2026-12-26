import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';

/// [draft] as it can be saved now: with no note, when the one that it points at
/// was deleted since it was chosen. The database would refuse the whole save.
///
/// It runs inside the queue of writes, after what was asked before it.
Future<TaskDraft> withNoteThatIsThere(Ref ref, TaskDraft draft) async {
  final note = draft.note;
  if (note == null || note.isNew) {
    return draft;
  }
  final text = await ref.read(notesRepositoryProvider).textOf(note.id);
  return text == null ? draft.withNote(null) : draft;
}
