import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// What is heard when a task goes from the column of [before] to the one of
/// [after]: that it is done, and an extreme one also blows out, that it starts
/// over, or else [otherwise].
List<AppSound> changeSounds({
  required Task before,
  required Task after,
  required AppSound otherwise,
}) {
  final wasDone = before.status == TaskStatus.done;
  final isDone = after.status == TaskStatus.done;
  if (isDone && !wasDone) {
    return [
      AppSound.complete,
      if (after.priority == TaskPriority.extreme) AppSound.blowOut,
    ];
  }
  return [wasDone && !isDone ? AppSound.reopen : otherwise];
}

/// Whether a task lights up when it is saved with the priority [after]: it is
/// created as extreme, with null [before], or raised to it. Moving or editing
/// one that already was does not light it.
bool lightsUp({required TaskPriority? before, required TaskPriority after}) {
  return after == TaskPriority.extreme && before != TaskPriority.extreme;
}

/// What is heard once a form or a command is saved: that something is new, with
/// null [before], or that it changed, and that it lights up.
List<AppSound> savedSounds({
  required TaskPriority? before,
  required TaskPriority after,
}) {
  return [
    before == null ? AppSound.create : AppSound.save,
    if (lightsUp(before: before, after: after)) AppSound.ignite,
  ];
}
