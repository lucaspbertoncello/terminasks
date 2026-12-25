import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

import '../look/routine_scene.dart';
import 'pump_task_form.dart';

/// The form of the occurrence of the routine [routineId] on [day], today by
/// default, as today's app opens it in the week of `routine_look.json`.
TaskFormState routineForm(String routineId, {Day? day}) {
  final scene = routineScene();
  final part = scene.parts.singleWhere((part) => part.routineId == routineId);
  return TaskFormState.of(
    occurrenceOf(part, day ?? formToday),
    category: scene.categories
        .where((category) => category.id == part.content.categoryId)
        .firstOrNull,
    repetition: Repetition.of(part.content.weekdays),
  );
}

/// The form of a new task in the week of `routine_look.json`, with [chosen]
/// marked in `escolher dias` when there is any.
TaskFormState routineNewForm({List<int> chosen = const []}) {
  final blank = TaskFormState.blank(
    day: formToday,
    category: routineScene().categories.first,
  );
  if (chosen.isEmpty) {
    return blank;
  }
  var repetition = Repetition.none.choosing(
    RepetitionKind.chosen,
    weekday: chosen.first,
  );
  for (final weekday in chosen.skip(1)) {
    repetition = repetition.toggled(weekday);
  }
  return blank.copyWith(repetition: repetition);
}
