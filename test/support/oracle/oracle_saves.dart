import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/create_routine.dart';
import 'package:terminasks/domain/routines/change/edit_routine.dart';
import 'package:terminasks/domain/routines/change/end_repetition.dart';
import 'package:terminasks/domain/routines/change/repeat_task.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/change/stop_routine.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/part_of.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import 'oracle_file.dart';
import 'oracle_routines.dart';
import 'oracle_tasks.dart';

/// The id that today's app gives to whatever a save creates.
const String oracleNewId = 'new';

/// What was asked of today's app, by the names in the file.
enum OracleSaveAction { create, onlyThisDay, all, stop, onlyThisDayOut, repeat }

/// Where today's app told what it saved, by the names in the file.
enum OracleNoticePlace { status, toast }

/// A saved task, and whether it was removed from its day.
typedef OracleSavedTask = ({Task task, bool isRemoved});

/// All that is saved: the parts of the routines and the tasks.
typedef OracleStore = ({List<RoutinePart> parts, List<OracleSavedTask> tasks});

/// A save of today's app: what was open in the form, what it said, what was
/// saved before and after it, and what the person was told and where.
typedef OracleSave = ({
  String name,
  OracleSaveAction action,
  Day today,
  Task? open,
  TaskDraft draft,
  Weekdays? weekdays,
  OracleStore before,
  OracleStore after,
  String notice,
  OracleNoticePlace place,
});

/// The saves of `routine_rules.json` that did [action].
List<OracleSave> oracleSaves(OracleSaveAction action) {
  final rules = readOracleFile('routine_rules.json') as Map<String, Object?>;
  final today = oracleDay(rules['today']);
  return [
    for (final json in oracleEntries(rules['saves']))
      if (json['action'] == action.name) _save(json, action, today),
  ];
}

/// What the form gave, written in [json], an object of an oracle file.
TaskDraft oracleDraft(Object? json) {
  final fields = json as Map<String, Object?>;
  return TaskDraft(
    title: fields['title'] as String,
    description: fields['description'] as String,
    day: oracleDay(fields['day']),
    times: TaskTimes(
      oracleTime(fields['startTime']),
      oracleTime(fields['endTime']),
    ),
    priority: oraclePriority(fields['priority']),
    categoryId: fields['categoryId'] as String?,
    note: null,
  );
}

/// What the rule of the action of [save] decides.
///
/// Throws an [ArgumentError] when it changes a single day, which no rule of a
/// routine decides.
RoutineSave? decideOracleSave(OracleSave save) {
  final (:parts, :tasks) = save.before;
  final draft = save.draft;
  final today = save.today;
  return switch ((save.action, save.open, save.weekdays)) {
    (OracleSaveAction.create, _, final weekdays?) => createRoutine(
      draft,
      weekdays,
      routineId: oracleNewId,
      partId: oracleNewId,
      today: today,
    ),
    (OracleSaveAction.all, final open?, final weekdays?) => editRoutine(
      open,
      draft,
      weekdays,
      parts: parts,
      newPartId: oracleNewId,
      today: today,
    ),
    (OracleSaveAction.all, final open?, null) => endRepetition(
      open,
      draft,
      parts: parts,
      dayTasks: [
        for (final (:task, :isRemoved) in tasks)
          if (task.day == open.day && !isRemoved) task,
      ],
      newTaskId: oracleNewId,
      today: today,
    ),
    (OracleSaveAction.stop, final open?, _) => stopRoutine(
      open,
      parts: parts,
      today: today,
    ),
    (OracleSaveAction.repeat, final open?, final weekdays?) => repeatTask(
      open,
      draft,
      weekdays,
      routineId: oracleNewId,
      partId: oracleNewId,
      today: today,
    ),
    _ => throw ArgumentError.value(save.name, 'save', 'has no rule'),
  };
}

OracleSave _save(
  Map<String, Object?> json,
  OracleSaveAction action,
  Day today,
) {
  final before = _store(json['before']);
  final weekdays = json['weekdays'] as List<Object?>?;
  final notice = json['notice'] as Map<String, Object?>;
  return (
    name: json['name'] as String,
    action: action,
    today: today,
    open: _open(json['open'] as String?, before),
    draft: oracleDraft(json['draft']),
    weekdays: weekdays == null ? null : Weekdays(weekdays.cast<int>()),
    before: before,
    after: _store(json['after']),
    notice: notice['text'] as String,
    place: OracleNoticePlace.values.byName(notice['place'] as String),
  );
}

OracleStore _store(Object? json) {
  final fields = json as Map<String, Object?>;
  return (
    parts: [
      for (final part in oracleEntries(fields['parts'])) oraclePart(part),
    ],
    tasks: [
      for (final task in oracleEntries(fields['tasks']))
        (task: oracleTask(task), isRemoved: task['removed'] as bool),
    ],
  );
}

/// The task [id] of [store], computed from its routine when nobody saved it.
Task? _open(String? id, OracleStore store) {
  if (id == null) {
    return null;
  }
  for (final (:task, isRemoved: _) in store.tasks) {
    if (task.id == id) {
      return task;
    }
  }
  final (:routineId, :day) =
      routineDayOf(id) ?? (throw FormatException('This task is not saved', id));
  final part = partOf(store.parts, routineId, day);
  if (part == null) {
    throw FormatException('This routine has no part', id);
  }
  return occurrenceOf(part, day);
}
