import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';

/// How the asking to save a form ended.
enum TaskFormOutcome {
  /// The task is in the database.
  saved,

  /// There is no title, and nothing was saved.
  titleMissing,

  /// The days to repeat on are to be chosen and none is marked. Nothing was
  /// saved.
  daysMissing,

  /// The database refused it, or the form was doing something else. Nothing was
  /// saved.
  refused,
}

/// What the fields of the form of a task may change.
///
/// The dialog is given this, and so reads no provider.
abstract interface class TaskFormChanges {
  /// Writes the title.
  void setTitle(String text);

  /// Writes the description.
  void setDescription(String text);

  /// Puts the deadline on [day].
  void setDay(Day day);

  /// Starts at [time]. The end goes along, so that the block kept by
  /// [holdBlock] is as long as it was.
  void setStart(ClockTime time);

  /// Ends at [time].
  void setEnd(ClockTime time);

  /// Keeps how long the block is now, for the next [setStart]. It is called
  /// when the start takes the focus.
  void holdBlock();

  /// Starts and ends with [preset].
  void choosePreset(DayPreset preset);

  /// Makes the task matter as much as [priority].
  void setPriority(TaskPriority priority);

  /// Puts the task in [category], or in none.
  void setCategory(Category? category);

  /// Points the task at the note [id], or at none.
  void chooseNote(String? id);

  /// Asks for a note to be created along with the task, named after it.
  void createNote();

  /// Repeats as [kind] says. The chosen days start with the weekday of the day
  /// in the form.
  void chooseRepetition(RepetitionKind kind);

  /// Marks or unmarks [weekday], from 1, Monday, to 7, among the chosen days.
  void toggleWeekday(int weekday);

  /// Creates a category called [name] and puts the task in it.
  ///
  /// Gives false when it is refused, and the status bar says why.
  Future<bool> createCategory(String name);
}
