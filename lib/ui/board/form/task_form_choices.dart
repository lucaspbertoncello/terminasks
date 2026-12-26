import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

/// What is chosen in a form, and not written: the priority, the category, the
/// note and the repetition.
mixin TaskFormChoices on Notifier<TaskFormState> implements TaskFormChanges {
  /// Takes [changed] as what the form shows. A change forgets the last refusal.
  @protected
  void change(TaskFormState changed) {
    state = changed.copyWith(failure: () => null);
  }

  @override
  void setPriority(TaskPriority priority) {
    change(state.copyWith(priority: priority));
  }

  @override
  void setCategory(Category? category) {
    change(state.copyWith(category: () => category));
  }

  @override
  void chooseNote(String? id) {
    final note = id == null ? null : (id: id, isNew: false);
    change(state.copyWith(note: () => note));
  }

  @override
  void createNote() {
    // The id is drawn once: trying to save again creates the same note.
    if (state.note?.isNew ?? false) {
      return;
    }
    final note = (id: ref.read(newIdProvider)(), isNew: true);
    change(state.copyWith(note: () => note));
  }

  @override
  void chooseRepetition(RepetitionKind kind) {
    final TaskFormState(:repetition, :day) = state;
    final chosen = repetition.choosing(kind, weekday: day.weekday);
    change(state.copyWith(repetition: chosen));
  }

  @override
  void toggleWeekday(int weekday) {
    change(state.copyWith(repetition: state.repetition.toggled(weekday)));
  }
}
