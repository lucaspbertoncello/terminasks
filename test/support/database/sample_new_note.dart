import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../tasks/sample_task.dart';
import 'sample_rows.dart';

/// A note about to be born.
final NewNote sampleNewNote = NewNote(
  id: 'n1',
  title: 'Regar',
  body: r'$ Regar',
);

/// [sampleTask], pointing at [sampleNewNote].
final Task taskWithNewNote = sampleTask().copyWith(
  noteId: () => sampleNewNote.id,
);

/// [sampleNewNote] as it is saved [at] a moment: at the root.
SampleRow sampleNewNoteRow({required String at}) {
  return {
    'id': 'n1',
    'folder_id': null,
    'title': 'Regar',
    'body': r'$ Regar',
    'created_at': at,
    'updated_at': at,
  };
}
