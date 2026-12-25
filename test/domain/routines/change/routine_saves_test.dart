import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/oracle/oracle_saves.dart';

/// What is saved once [change] is applied to [store], as the database does it.
OracleStore _applied(RoutineChange change, OracleStore store) {
  final updated = {for (final task in change.updated) task.id: task};
  return (
    parts: [
      for (final part in store.parts)
        if (part.routineId != change.routineId) part,
      ...change.parts,
    ],
    tasks: [
      for (final (:task, :isRemoved) in store.tasks)
        if (!_isDropped(task, change))
          (task: updated[task.id] ?? task, isRemoved: isRemoved),
      if (change.created case final created?) (task: created, isRemoved: false),
    ],
  );
}

bool _isDropped(Task task, RoutineChange change) {
  final since = change.dropsOpenSince;
  return since != null &&
      task.routineId == change.routineId &&
      !task.day.isBefore(since) &&
      task.status != TaskStatus.done;
}

void main() {
  for (final action in [
    OracleSaveAction.create,
    OracleSaveAction.all,
    OracleSaveAction.stop,
    OracleSaveAction.repeat,
  ]) {
    group(action.name, () {
      for (final save in oracleSaves(action)) {
        test(save.name, () {
          final decided = decideOracleSave(save);
          if (decided == null) {
            fail('Nothing was decided');
          }
          final saved = _applied(decided.change, save.before);

          expect(saved.parts, save.after.parts);
          expect(saved.tasks, save.after.tasks);
          expect(decided.notice, save.notice);
        });
      }
    });
  }
}
