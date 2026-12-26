import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// What a form is of, which nothing in it changes: the task as it was, null for
/// a new one, how it repeated and whether the form is of its whole routine.
typedef TaskFormOpened = ({
  Task? task,
  Repetition repetition,
  bool isWholeRoutine,
});
