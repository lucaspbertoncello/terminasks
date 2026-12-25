import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/day_move.dart';
import 'package:terminasks/ui/shared/motion/entrance.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The change from a day to another on the stage of the board: the cards of
/// before go away, and then the ones of the new day come in.
class DayChange {
  /// Creates it for a stage that stands still. It calls [_onGone] when it is
  /// time for the new day.
  DayChange(this._onGone);

  final VoidCallback _onGone;

  Timer? _wait;
  BoardPicture? _leaving;
  bool _isLater = true;
  bool _isAwaited = false;

  DayMove? _away;
  Map<String, DayMove> _into = const {};

  // The columns that the new day came without cards in, and which of the days
  // that came it is.
  Set<TaskStatus> _emptied = const {};
  int _turn = 0;

  /// The day of before, while its cards go away; null when there is none.
  BoardPicture? get leaving => _leaving;

  /// Whether the new day came before its cards were read.
  bool get isAwaited => _isAwaited;

  /// What the card of the task [id] does.
  DayMove? moveOf(String id) => _away ?? _into[id];

  /// Whether the last day that was opened comes after the one before it.
  // Only who comes in changes: the cards of before are already on their way.
  set isLater(bool isLater) => _isLater = isLater;

  /// Takes away the cards of [picture].
  void leave(BoardPicture picture, TerminalMotion motion) {
    _leaving = picture;
    _away = DayMove.away(isLater: _isLater);
    _wait = Timer(motion.dayInDelay, _onGone);
  }

  /// Brings in the cards of [picture], or waits for them to be read.
  void enter(BoardPicture picture, TerminalMotion motion) {
    settle();
    final columns = picture.columns ?? const <BoardColumn>[];
    _isAwaited = picture.columns == null;
    _turn++;
    _emptied = {
      for (final (:status, :tasks) in columns)
        if (tasks.isEmpty) status,
    };
    _into = {
      for (final (:status, :tasks) in columns)
        for (final (row, task) in tasks.indexed)
          task.id: DayMove.into(
            isLater: _isLater,
            // The column of the late ones counts, also when it is hidden.
            delay:
                motion.dayInColumnStep * status.index +
                motion.dayInRowStep * row,
          ),
    };
  }

  /// The day came: what is on its way goes on, and nothing else comes in with
  /// it, such as a card that goes to another column.
  void forget() {
    _into = const {};
    _emptied = const {};
  }

  /// Ends the change at once.
  void settle() {
    _wait?.cancel();
    _wait = null;
    _leaving = null;
    _away = null;
    _isAwaited = false;
    forget();
  }

  /// Brings in the [note] of the empty column of [status], with the day.
  Widget dressNote(TaskStatus status, Widget note) {
    return _DayNote(turn: _turn, isNew: _emptied.contains(status), child: note);
  }
}

/// What an empty column says, which comes from transparent on each new day.
class _DayNote extends StatelessWidget {
  const _DayNote({
    required this.turn,
    required this.isNew,
    required this.child,
  });

  final int turn;
  final bool isNew;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = TerminalTheme.of(context).motion;
    return Entrance(
      cue: turn,
      isNew: isNew,
      delay: motion.emptyTextInDelay,
      duration: motion.emptyTextIn,
      builder: (way, _) => FadeTransition(opacity: way, child: child),
    );
  }
}
