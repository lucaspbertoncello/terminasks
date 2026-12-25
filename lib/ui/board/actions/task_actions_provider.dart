import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/actions/task_actions.dart';

/// What the person may do to a task of the board.
final Provider<TaskActions> taskActionsProvider = Provider(TaskActions.new);
