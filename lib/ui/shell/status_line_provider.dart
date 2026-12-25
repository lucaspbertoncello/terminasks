import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// What the status bar says: the question of whether to delete a task while it
/// is open, and otherwise the message, if there is one.
final Provider<StatusMessage?> statusLineProvider = Provider((ref) {
  return switch (ref.watch(openLayerProvider)) {
    DeleteQuestionLayer(:final task) => StatusMessage(
      deleteQuestionText(task),
      kind: StatusMessageKind.failure,
    ),
    _ => ref.watch(statusMessageProvider),
  };
});
