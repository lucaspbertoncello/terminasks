import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../oracle/oracle_categories.dart';
import '../oracle/oracle_file.dart';
import '../oracle/oracle_tasks.dart';
import 'notes_scene.dart';

/// What today's app was showing when it was measured. The [crowd] is there only
/// in the state `boardFull`, with the other tasks. The tasks point at notes of
/// [book], whose texts are the [bodies].
typedef TodayScene = ({
  DateTime now,
  List<Category> categories,
  List<Task> tasks,
  List<Task> crowd,
  NoteBook book,
  Map<String, String> bodies,
});

/// Reads the scene of `board_look.json`.
TodayScene todayScene() {
  final file = readOracleFile('board_look.json') as Map<String, Object?>;
  final written = file['book'] as Map<String, Object?>;
  final book = sceneBook(written);
  return (
    now: DateTime.parse(file['now'] as String),
    categories: oracleCategories(file['categories']),
    tasks: _noted(file['tasks'], book),
    crowd: _noted(file['crowd'], book),
    book: book,
    bodies: sceneBodies(written),
  );
}

/// The tasks written in [json] with their notes. One that points at a note that
/// [book] does not have is left with none: the database would refuse it.
List<Task> _noted(Object? json, NoteBook book) {
  return [
    for (final entry in oracleEntries(json))
      if (entry['noteId'] case final String id when book.find(id) != null)
        oracleTask(entry).copyWith(noteId: () => id)
      else
        oracleTask(entry),
  ];
}
