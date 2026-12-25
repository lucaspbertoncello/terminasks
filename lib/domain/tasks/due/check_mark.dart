import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// What the box of [task] has inside its brackets at [now]: `x` when it is
/// done, `-` when it was skipped, `!` when it is late or over, or a space.
String checkMark(Task task, {required DateTime now}) {
  return switch (dueKind(task, now: now)) {
    DueKind.done => 'x',
    DueKind.skipped => '-',
    DueKind.late || DueKind.over => '!',
    DueKind.soon || DueKind.future => ' ',
  };
}
