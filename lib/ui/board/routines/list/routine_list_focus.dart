import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/line_focuses.dart';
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

  @override
  FocusNode heirNode(RoutineRowFocus line) => line.stop;

  @override
  FocusNode get emptyNode => newTask;

  @override
  void dispose() {
    super.dispose();
    box.dispose();
    newTask.dispose();
  }
}
