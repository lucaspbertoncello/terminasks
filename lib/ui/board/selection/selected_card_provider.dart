import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// The selected task, or null when it is not on screen: in the columns of the
/// board or, with the agenda, in the open week. The heatmap has none.
///
/// It lets go of what it reads with who asks for it: the weeks of the agenda
/// are not followed from the board.
final Provider<Task?> selectedCardProvider = Provider.autoDispose((ref) {
  final id = ref.watch(selectedTaskProvider);
  if (id == null) {
    return null;
  }
  return switch (ref.watch(viewProvider)) {
    AppView.agenda => ref.watch(agendaProvider).value?.taskOf(id),
    AppView.board =>
      ref
          .watch(boardProvider)
          .value
          ?.columns
          .expand((column) => column.tasks)
          .where((task) => task.id == id)
          .firstOrNull,
    AppView.heatmap => null,
  };
});
