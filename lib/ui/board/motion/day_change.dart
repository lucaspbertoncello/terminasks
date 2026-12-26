import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/day_move.dart';
import 'package:terminasks/ui/board/motion/stage_turn.dart';
import 'package:terminasks/ui/shared/motion/entrance.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The change from a day to another on the stage of the board: the cards of
/// before go away, and then the ones of the new day come in.
class DayChange {
  /// Creates it for a stage that stands still. It calls [_onGone] when it is
  /// time for the new day. The cards that the [turn] of the day brings do not
  /// come in with the others.
  DayChange(this._onGone, {required this.turn});

  final VoidCallback _onGone;

  /// What moves when it is the day that turns.
  final StageTurn turn;

  Timer? _wait;
  BoardPicture? _leaving;
  bool _isLater = true;
  bool _isAwaited = false;

  DayMove? _away;
  Map<String, DayMove> _into = const {};

  // The columns that the new day came without cards in, and which of the days
  // that came it is.
  Set<TaskStatus> _emptied = const {};
  int _changes = 0;

  /// The day of before, while its cards go away; null when there is none.
  BoardPicture? get leaving => _leaving;

  /// Whether the new day came before its cards were read.
  bool get isAwaited => _isAwaited;

  /// What the card of the task [id] does.
  DayMove? moveOf(String id) => turn.brings(id) ? null : _away ?? _into[id];

  /// Whether the card of the task [id] is out of reach: its day leaves, or the
  /// turn of the day takes it or brings it.
  bool isAway(String id) => leaving != null || turn.isAway(id);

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
    _end();
    final columns = picture.columns ?? const <BoardColumn>[];
    _isAwaited = picture.columns == null;
    if (!_isAwaited) {
      turn.enterDay();
    }
    _changes++;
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
    _forgetDay();
    turn.forget();
  }

  /// Ends the change at once, and the turn of the day.
  void settle() {
    _end();
    turn.settle();
  }

  void _end() {
    _wait?.cancel();
    _wait = null;
    _leaving = null;
    _away = null;
    _isAwaited = false;
    _forgetDay();
  }

  void _forgetDay() {
    _into = const {};
    _emptied = const {};
  }

  /// Brings in the [note] of the empty column of [status], with the day.
  Widget dressNote(TaskStatus status, Widget note) {
    return _DayNote(
      change: _changes,
      isNew: _emptied.contains(status),
      child: note,
    );
  }
}

/// What an empty column says, which comes from transparent on each new day.
class _DayNote extends StatelessWidget {
  const _DayNote({
    required this.change,
    required this.isNew,
    required this.child,
  });

  final int change;
  final bool isNew;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = TerminalTheme.of(context).motion;
    return Entrance(
      cue: change,
      isNew: isNew,
      delay: motion.emptyTextInDelay,
      duration: motion.emptyTextIn,
      builder: (way, _) => FadeTransition(opacity: way, child: child),
    );
  }
}
