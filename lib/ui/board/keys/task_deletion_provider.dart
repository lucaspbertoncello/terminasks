import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/keys/task_deletion.dart';

/// Who asks before deleting a task by the keyboard.
final Provider<TaskDeletion> taskDeletionProvider = Provider(TaskDeletion.new);
