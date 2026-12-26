import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure_text.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/status_bar/brief_notice.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Deletes a task by the keyboard: asks at the foot of the window, and does
/// what is answered.
class TaskDeletion {
  /// Creates the deletion over the providers of the app.
  const TaskDeletion(this._ref);

  final Ref _ref;

  OpenLayerNotifier get _layers => _ref.read(openLayerProvider.notifier);

  StatusMessageNotifier get _messages =>
      _ref.read(statusMessageProvider.notifier);

  /// Asks whether to delete [task].
  void ask(Task task) {
    _layers.open(DeleteQuestionLayer(task));
    _ref.read(announceProvider)(deleteQuestionText(task));
  }

  /// Leaves the task where it is.
  void cancel() {
    _layers.close();
    _messages.show(deletionCancelledText, duration: briefNotice);
  }

  /// Deletes [task], the one of a routine only from its day. Once its card is
  /// gone, the cursor goes to the card below, or else to the one above.
  Future<void> confirm(Task task) async {
    final walk = _ref.read(cursorWalkProvider);
    final heir = walk.heirOf(task.id);
    _layers.finish();
    final failure = await _ref.read(taskActionsProvider).remove(task.id);
    if (!_ref.mounted) {
      return;
    }
    if (failure != null) {
      _messages.showFailure(writeFailureText(failure));
      return;
    }
    _messages.show(deletedNotice(task), kind: StatusMessageKind.success);
    await walk.pass(from: task.id, to: heir);
  }
}
