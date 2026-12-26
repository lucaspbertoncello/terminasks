import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/actions/task_change.dart';
import 'package:terminasks/ui/board/drag/card_drag.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';

/// Saves a card where it was dropped, and answers the drag once the board has
/// what was saved: there is no moment in which it shows the card where it was.
class CardDrop {
  /// Creates it over the providers of the board.
  const CardDrop(this._ref);

  final WidgetRef _ref;

  /// Saves the task of [drag] between the ones beside it in [columns], which
  /// are what the person sees.
  Future<void> save(CardDrag drag, List<BoardColumn> columns) async {
    final notifier = _ref.read(cardDragProvider.notifier);
    final position = _positionOf(drag, columns);
    final changesNothing =
        drag.over == drag.task.status && position == drag.task.position;
    Task? saved;
    try {
      final change = await _ref
          .read(taskActionsProvider)
          .drop(drag.task.id, to: drag.over, position: position);
      if (change != null && _ref.context.mounted) {
        await _seen(change, drag.task);
        saved = change.after;
      }
    } finally {
      notifier.answer(saved, isRefused: saved == null && !changesNothing);
    }
  }

  double _positionOf(CardDrag drag, List<BoardColumn> columns) {
    final others = columns
        .where((column) => column.status == drag.over)
        .expand((column) => column.tasks)
        .where((task) => task.id != drag.task.id)
        .toList();
    return positionBetween(
      others.take(drag.place).lastOrNull?.position,
      others.skip(drag.place).firstOrNull?.position,
    );
  }

  /// Ends when what there is to show is not the task as it was: neither as the
  /// board had it, [held], nor as [change] found it in the database.
  Future<void> _seen(TaskChange change, Task held) async {
    final old = {held, change.before}..remove(change.after);
    bool isSeen(BoardPicture picture) {
      return !old.contains(taskIn(picture.columns ?? const [], held.id));
    }

    final seen = Completer<void>();
    final following = _ref.listenManual(boardPictureProvider, (_, picture) {
      if (isSeen(picture) && !seen.isCompleted) {
        seen.complete();
      }
    }, fireImmediately: true);
    await seen.future;
    following.close();
  }
}
