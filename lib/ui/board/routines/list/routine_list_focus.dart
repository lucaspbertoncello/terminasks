import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/ui/board/layer/line_focuses.dart';
import 'package:terminasks/ui/board/layer/panel_focus.dart';
import 'package:terminasks/ui/board/routines/list/routine_row_focus.dart';

/// The focus of each thing of the list of the routines, and where it goes when
/// the list moves it.
final class RoutineListFocus extends LineFocuses<RoutineRowFocus> {
  /// Creates the focus of a list.
  RoutineListFocus() : super(RoutineRowFocus.new);

  /// The focus of the box, where it is when the list opens.
  final FocusNode box = FocusNode();

  /// The focus of `+ nova tarefa fixa`.
  final FocusNode newTask = FocusNode();

  /// Who gets the focus when the line of the routine [id], one of [before],
  /// goes and [left] are the ones that stay: `parar` of the next line, or of
  /// the one before when it was the last, or the new task without any.
  FocusNode heirOf(
    String id, {
    required List<ListedRoutine> before,
    required List<ListedRoutine> left,
  }) {
    final heir = heirLine(
      id,
      before: [for (final routine in before) routine.part.routineId],
      left: [for (final routine in left) routine.part.routineId],
    );
    return heir == null ? newTask : of(heir).stop;
  }

  @override
  void dispose() {
    super.dispose();
    box.dispose();
    newTask.dispose();
  }
}
