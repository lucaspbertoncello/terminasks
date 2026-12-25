import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

/// The selected task, or null when it is not in the columns on screen.
final Provider<Task?> selectedCardProvider = Provider((ref) {
  final id = ref.watch(selectedTaskProvider);
  final columns = ref.watch(boardProvider).value?.columns ?? const [];
  return columns
      .expand((column) => column.tasks)
      .where((task) => task.id == id)
      .firstOrNull;
});
