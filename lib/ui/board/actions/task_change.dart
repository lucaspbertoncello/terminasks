import 'package:terminasks/domain/tasks/task.dart';

/// A task as it was and as it was saved.
typedef TaskChange = ({Task before, Task after});

/// Whether [shown], what a screen has of the task of [change], is still the task
/// as it was, either as that screen had it, [held], or as [change] found it in
/// the database, unless that is also how it was saved.
bool isStillOld(TaskChange change, {required Task held, required Task? shown}) {
  return shown != change.after && (shown == held || shown == change.before);
}
