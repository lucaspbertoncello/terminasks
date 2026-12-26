import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// What a save of a routine changes, and what the person is told once it is
/// done: the rule that decides the one also knows the other.
typedef RoutineSave = ({RoutineChange change, String notice});

/// What a change of a routine does to the database, all in one go.
final class RoutineChange {
  /// Creates the change.
  RoutineChange({
    required this.routineId,
    required List<RoutinePart> parts,
    List<Task> updated = const [],
    this.created,
    this.dropsOpenSince,
  }) : parts = List.unmodifiable(parts),
       updated = List.unmodifiable(updated);

  /// Creates the change of the routine that gave [open].
  ///
  /// Throws an [ArgumentError] when [open] is an ordinary task.
  factory RoutineChange.ofOpen(
    Task open, {
    required List<RoutinePart> parts,
    List<Task> updated = const [],
    Day? dropsOpenSince,
  }) {
    return RoutineChange(
      routineId:
          open.routineId ??
          (throw ArgumentError.value(open, 'open', 'has no routine')),
      parts: parts,
      updated: updated,
      dropsOpenSince: dropsOpenSince,
    );
  }

  /// The routine that changes.
  final String routineId;

  /// All the parts that the routine has after the change.
  final List<RoutinePart> parts;

  /// The tasks to rewrite, by id: one that was never saved stays that way.
  final List<Task> updated;

  /// The ordinary task that is born, or null.
  final Task? created;

  /// The day from which on the tasks of the routine that were not done go away,
  /// the removed ones too; null when they all stay.
  final Day? dropsOpenSince;

  /// Whether something that this change saves points at the note [noteId].
  bool pointsAt(String noteId) {
    return parts.any((part) => part.content.noteId == noteId) ||
        updated.any((task) => task.noteId == noteId) ||
        created?.noteId == noteId;
  }
}
