import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/tasks/form/block_length.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

/// Writes in [log] what the fields ask, and changes [form] as the notifier of
/// the form would.
final class FakeFormChanges implements TaskFormChanges {
  /// Creates the changes over [form].
  FakeFormChanges(this.form, this.log, {this.onCreateCategory})
    : _heldMinutes = blockMinutes(form.value.start, form.value.end);

  /// What the dialog shows.
  final ValueNotifier<TaskFormState> form;

  /// What was asked, in order.
  final List<String> log;

  /// Creates a category, and says whether it could; without it, it can.
  final Future<bool> Function(String name)? onCreateCategory;

  int _heldMinutes;

  @override
  void setTitle(String text) {
    log.add('title $text');
    form.value = form.value.copyWith(title: text, isTitleMissing: false);
  }

  @override
  void setDescription(String text) {
    log.add('description $text');
    form.value = form.value.copyWith(description: text);
  }

  @override
  void setDay(Day day) {
    log.add('day $day');
    form.value = form.value.copyWith(day: day);
  }

  @override
  void setStart(ClockTime time) {
    log.add('start $time');
    final end = carriedEnd(time, minutes: _heldMinutes);
    form.value = form.value.copyWith(start: () => time, end: end);
  }

  @override
  void setEnd(ClockTime time) {
    log.add('end $time');
    form.value = form.value.copyWith(end: time);
  }

  @override
  void holdBlock() {
    log.add('hold');
    _heldMinutes = blockMinutes(form.value.start, form.value.end);
  }

  @override
  void choosePreset(DayPreset preset) {
    log.add('preset ${preset.name}');
    form.value = form.value.copyWith(
      start: () => preset.start,
      end: preset.end,
    );
  }

  @override
  void setPriority(TaskPriority priority) {
    log.add('priority ${priority.name}');
    form.value = form.value.copyWith(priority: priority);
  }

  @override
  void setCategory(Category? category) {
    log.add('category ${category?.name}');
    form.value = form.value.copyWith(category: () => category);
  }

  @override
  void chooseNote(String? id) {
    log.add('note $id');
    form.value = form.value.copyWith(
      note: () => id == null ? null : (id: id, isNew: false),
    );
  }

  @override
  void createNote() {
    log.add('new note');
    form.value = form.value.copyWith(note: () => (id: 'drawn', isNew: true));
  }

  @override
  void chooseRepetition(RepetitionKind kind) {
    log.add('repeat ${kind.name}');
    final TaskFormState(:repetition, :day) = form.value;
    form.value = form.value.copyWith(
      repetition: repetition.choosing(kind, weekday: day.weekday),
    );
  }

  @override
  void toggleWeekday(int weekday) {
    log.add('weekday $weekday');
    form.value = form.value.copyWith(
      repetition: form.value.repetition.toggled(weekday),
    );
  }

  @override
  Future<bool> createCategory(String name) async {
    log.add('create $name');
    return await onCreateCategory?.call(name) ?? true;
  }
}
