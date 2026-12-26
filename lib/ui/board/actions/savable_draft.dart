import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/chosen_note.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';

/// [draft] as it can be saved now: without the note and without the category
/// that were deleted since they were chosen. The database would refuse the whole
/// save.
///
/// It runs inside the queue of writes, after what was asked before it. It reads
/// [ref] only before it first waits: the app may go while it does.
Future<TaskDraft> savableDraft(Ref ref, TaskDraft draft) async {
  final noteExists = ref.read(notesRepositoryProvider).exists;
  final readCategories = ref.read(categoriesRepositoryProvider).all;
  var savable = draft;
  if (await _isNoteGone(draft.note, noteExists)) {
    savable = savable.withNote(null);
  }
  if (await _isCategoryGone(draft.categoryId, readCategories)) {
    savable = savable.withoutCategory();
  }
  return savable;
}

/// A new note is born with the task.
Future<bool> _isNoteGone(
  ChosenNote? note,
  Future<bool> Function(String id) exists,
) async {
  if (note == null || note.isNew) {
    return false;
  }
  return !await exists(note.id);
}

Future<bool> _isCategoryGone(
  String? id,
  Future<List<Category>> Function() readAll,
) async {
  if (id == null) {
    return false;
  }
  return !(await readAll()).any((category) => category.id == id);
}
