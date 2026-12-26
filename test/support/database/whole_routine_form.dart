import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../routines/sample_part.dart';
import '../routines/water_category.dart';
import 'form_scene.dart';

/// The form of the whole of the routine `r1`, which repeats every day or has
/// [parts], over a board with [tasks], some of them [removed] from their day,
/// on [openDay] or, when it is not given, on today.
Future<FormScene> wholeRoutineForm({
  List<RoutinePart>? parts,
  List<Task> tasks = const [],
  Set<String> removed = const {},
  Day? openDay,
}) {
  return FormScene.of(
    tasks,
    target: const RoutineTarget('r1'),
    parts: parts ?? [samplePart()],
    removed: removed,
    categories: [waterCategory],
    openDay: openDay,
  );
}
