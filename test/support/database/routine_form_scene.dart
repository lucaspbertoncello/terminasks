import 'package:terminasks/domain/routines/routine_part.dart';

import '../routines/sample_part.dart';
import '../routines/water_category.dart';
import '../tasks/sample_task.dart';
import 'form_scene.dart';

/// The id of the one of today of the routine of [samplePart].
const String todayRoutineId = 'r1@2026-12-24';

/// The form of the task [taskId], or of a new one when it is null, over a board
/// with the ordinary `t1` and the routine that has [parts], by default one that
/// repeats every day.
Future<FormScene> routineFormScene({
  String? taskId = todayRoutineId,
  List<RoutinePart>? parts,
}) {
  return FormScene.of(
    [sampleTask()],
    taskId: taskId,
    parts: parts ?? [samplePart()],
    categories: [waterCategory],
  );
}
