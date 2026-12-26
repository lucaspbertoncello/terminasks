import 'package:terminasks/data/categories/categories_repository.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';

import 'fill_notes.dart';
import 'save_parts.dart';

/// Puts [tasks] in [database], in a single transaction, and the routines that
/// have [parts]. The [categories], when given, take the place of the five that a
/// new database has. The folders and notes of [book] go in before the tasks that
/// point at them, with the [bodies] as their texts, by the id of the note.
///
/// The ones of [removed], ids among [tasks], are then deleted from their day.
Future<void> fillBoard(
  AppDatabase database, {
  required DateTime Function() now,
  List<Task> tasks = const [],
  List<RoutinePart> parts = const [],
  Set<String> removed = const {},
  List<Category>? categories,
  NoteBook? book,
  Map<String, String> bodies = const {},
}) {
  return database.transaction(() async {
    if (categories != null) {
      await database.delete(database.categoriesTable).go();
      final repository = CategoriesRepository(database, now: now);
      for (final category in categories) {
        await repository.add(category);
      }
    }
    if (book != null) {
      await fillNotes(database, book, bodies: bodies);
    }
    await saveParts(database, parts, now: now);
    final repository = TasksRepository(database, now: now);
    for (final task in tasks) {
      await repository.add(task);
    }
    for (final id in removed) {
      await repository.delete(id);
    }
  });
}
