import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../routines/sample_part.dart';
import '../routines/water_category.dart';
import 'actions_scene.dart';

/// The Thursday of today, in the tests of a whole routine.
final Day wholeToday = Day(2026, 12, 24);

/// The day before [wholeToday].
final Day wholeYesterday = Day(2026, 12, 23);

/// The day after [wholeToday].
final Day wholeTomorrow = Day(2026, 12, 25);

/// The Monday after [wholeToday].
final Day wholeMonday = Day(2026, 12, 28);

/// The board of the routine `r1`, which repeats every day or has [parts], with
/// [tasks] in the database, some of them [removed] from their day.
///
/// Each new thing takes the next number: `new1`, `new2`.
Future<ActionsScene> wholeRoutineScene({
  List<RoutinePart>? parts,
  List<Task> tasks = const [],
  Set<String> removed = const {},
  List<Override> overrides = const [],
}) {
  var count = 0;
  return ActionsScene.of(
    tasks,
    parts: parts ?? [samplePart()],
    removed: removed,
    categories: [waterCategory],
    overrides: [
      newIdProvider.overrideWithValue(() => 'new${++count}'),
      ...overrides,
    ],
  );
}

/// The part of another routine, `r0`, of every day.
final RoutinePart sweepPart = samplePart(
  id: 'p0',
  routineId: 'r0',
  title: 'Varrer',
);

/// The one of today of the routine of [sweepPart], ahead of the one of `r1`.
final Task sweepToday = routineTaskOn(
  wholeToday,
  part: sweepPart,
).copyWith(position: -5);

/// The board of the routine `r1` and, ahead of it today, of the one of
/// [sweepPart], both with the task of today in the database.
Future<ActionsScene> twoRoutinesScene() {
  return wholeRoutineScene(
    parts: [sweepPart, samplePart()],
    tasks: [sweepToday, routineTaskOn(wholeToday)],
  );
}

/// The one of [day] of the routine of [part], by default the [samplePart], done
/// when [isDone], with another [id] when it was an ordinary task before.
Task routineTaskOn(
  Day day, {
  RoutinePart? part,
  bool isDone = false,
  String? id,
}) {
  final task = occurrenceOf(part ?? samplePart(), day);
  return Task(
    id: id ?? task.id,
    title: task.title,
    description: task.description,
    day: day,
    dueDay: day,
    startTime: task.startTime,
    endTime: task.endTime,
    hasNoTime: task.hasNoTime,
    status: isDone ? TaskStatus.done : TaskStatus.todo,
    priority: task.priority,
    position: task.position,
    categoryId: task.categoryId,
    noteId: task.noteId,
    lateFromDay: null,
    doneOnDay: isDone ? day : null,
    routineId: task.routineId,
  );
}

/// What the board shows of a day.
extension ShownDays on ActionsScene {
  /// The tasks on the board of [day].
  Future<List<Task>> tasksOn(Day day) {
    return container.read(tasksRepositoryProvider).ofDay(day);
  }

  /// The titles of the tasks on the board of [day].
  Future<List<String>> titlesOn(Day day) async {
    return [for (final task in await tasksOn(day)) task.title];
  }
}
