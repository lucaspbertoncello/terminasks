import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../routines/sample_part.dart';
import '../routines/water_category.dart';
import '../tasks/sample_task.dart';
import 'form_scene.dart';

/// The id of the one of today of the routine of [samplePart].
const String todayRoutineId = 'r1@2026-12-24';

/// The form of [target], the one of today of the routine when it is not given,
/// over a board with the ordinary `t1` and the routine that has [parts], by
/// default one that repeats every day.
Future<FormScene> routineFormScene({
  TaskFormTarget target = const TaskTarget(todayRoutineId),
  List<RoutinePart>? parts,
  List<Override> overrides = const [],
}) {
  return FormScene.of(
    [sampleTask()],
    target: target,
    parts: parts ?? [samplePart()],
    categories: [waterCategory],
    overrides: overrides,
  );
}
