import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/board/cursor_moves.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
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

  /// Deletes [task], the one of a routine only from its day. The cursor goes to
  /// the card below, or else to the one above.
  Future<void> confirm(Task task) async {
    final heir = _heirOf(task.id);
    _layers.close();
    final failure = await _ref.read(taskActionsProvider).remove(task.id);
    if (!_ref.mounted) {
      return;
    }
    if (failure != null) {
      _messages.showFailure(writeFailureText(failure));
      return;
    }
    _messages.show(deletedNotice(task), kind: StatusMessageKind.success);
    await _leaving(task.id);
    if (_ref.mounted) {
      await _passCursor(from: task.id, to: heir);
    }
  }

  /// The card that gets the cursor of the task [id], or null when it is alone
  /// in its column, or not on the board: another day may have been opened.
  String? _heirOf(String id) {
    if (!_isOnBoard(id)) {
      return null;
    }
    final columns = _ref.read(boardProvider).value?.columns ?? const [];
    for (final move in [CursorMove.down, CursorMove.up]) {
      final beside = moveCursor(columns, id, move);
      if (beside != id) {
        return beside;
      }
    }
    return null;
  }

  bool _isOnBoard(String? id) {
    final columns = _ref.read(boardProvider).value?.columns ?? const [];
    return columns.any((column) => column.tasks.any((task) => task.id == id));
  }

  /// Waits for the board to be without the task [id]. Its card is still on the
  /// screen by then, and can let the focus go before it leaves.
  Future<void> _leaving(String id) async {
    final left = Completer<void>();
    final board = _ref.listen(boardProvider, (_, _) {
      if (!_isOnBoard(id) && !left.isCompleted) {
        left.complete();
      }
    }, fireImmediately: true);
    await left.future;
    board.close();
  }

  Future<void> _passCursor({required String from, required String? to}) async {
    // The person may have gone somewhere else in the meantime.
    if (_ref.read(selectedTaskProvider) != from) {
      return;
    }
    final walk = _ref.read(cursorWalkProvider);
    if (to == null || !_isOnBoard(to)) {
      walk.letGo();
      return;
    }
    if (_isFocusFree()) {
      walk.goTo(to);
    } else {
      _ref.read(selectedTaskProvider.notifier).select(to);
    }
    // The card only takes the place of the other one in the next frame.
    await WidgetsBinding.instance.endOfFrame;
    if (_ref.mounted && _ref.read(selectedTaskProvider) == to) {
      walk.show(to);
    }
  }

  /// Whether the focus is still with the cards, or with nobody.
  bool _isFocusFree() {
    final focused = FocusManager.instance.primaryFocus;
    return _ref.read(openLayerProvider) == null &&
        (focused == null ||
            focused is FocusScopeNode ||
            CursorWalk.isInCard(focused));
  }
}
