import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/notes/state/note_book_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

import '../look/notes_scene.dart';
import '../routines/water_category.dart';
import '../tasks/sample_task.dart';
import 'form_scene.dart';
import 'sample_rows.dart';

/// [sampleTask] pointing at the note `moving` of the scene.
final Task movingTask = sampleTask().copyWith(noteId: () => 'moving');

/// The form of [target] over a board with [tasks], the routines of [parts] and
/// the notes of the scene, opened after the book was read.
///
/// The [books] take the place of what is read from the database: the form opens
/// as soon as they give one or fail and, when they give nothing, with the book
/// still to be read. Each new thing takes the next number: `new1`, `new2`.
Future<FormScene> noteFormScene({
  List<Task> tasks = const [],
  TaskFormTarget target = const NewTaskTarget(),
  List<RoutinePart> parts = const [],
  Stream<NoteBook>? books,
  List<Override> overrides = const [],
}) {
  var count = 0;
  return FormScene.of(
    tasks,
    target: target,
    parts: parts,
    categories: [waterCategory],
    book: notesScene().book,
    beforeOpening: _readBook,
    overrides: [
      newIdProvider.overrideWithValue(() => 'new${++count}'),
      if (books != null) savedBookProvider.overrideWith((_) => books),
      ...overrides,
    ],
  );
}

Future<void> _readBook(ProviderContainer board) async {
  board.listen(noteBookProvider, (_, _) {}, onError: (_, _) {});
  await pumpEventQueue();
}

/// Each note saved by [scene], by its id.
Future<Map<Object?, SampleRow>> notesSaved(FormScene scene) async {
  final rows = await rowsOf(scene.board.database, 'notes');
  return {for (final row in rows) row['id']: row};
}
