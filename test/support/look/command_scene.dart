import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../oracle/oracle_categories.dart';
import '../oracle/oracle_file.dart';
import '../oracle/oracle_routines.dart';
import '../oracle/oracle_tasks.dart';
import 'notes_scene.dart';

/// What today's app was showing when the panels and the command line were
/// measured.
///
/// The [unused] category is the one that no task has, [many] are the nine that
/// come after [categories] in the state `categoriesSmallest`, and [book] is the
/// one of the notes, that the tasks point at.
typedef CommandScene = ({
  DateTime now,
  List<Category> categories,
  Category unused,
  List<Category> many,
  List<RoutinePart> parts,
  List<Task> tasks,
  NoteBook book,
});

/// Reads the scene of `command_look.json`.
CommandScene commandScene() {
  final file = readOracleFile('command_look.json') as Map<String, Object?>;
  return (
    now: DateTime.parse(file['now'] as String),
    categories: oracleCategories(file['categories']),
    unused: oracleCategories([file['unused']]).single,
    many: oracleCategories(file['many']),
    parts: oracleEntries(file['parts']).map(oraclePart).toList(),
    tasks: oracleEntries(file['tasks']).map(oracleTask).toList(),
    book: notesScene().book,
  );
}
