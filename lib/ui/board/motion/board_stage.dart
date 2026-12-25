import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/empty_column_text.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/board_flights.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/board_scene.dart';
import 'package:terminasks/ui/board/motion/day_change.dart';
import 'package:terminasks/ui/board/motion/held_cards.dart';
import 'package:terminasks/ui/board/motion/slide_cards.dart';
import 'package:terminasks/ui/board/motion/stage_card.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What is on the stage of the board, and what each part of it does to get to
/// what there is to show.
///
/// The stage is built again after each call that changes it.
class BoardStage {
  /// Creates it with [_picture], with nothing moving, in the [_context] of the
  /// stage. When [_day] tells that the cards of a day are gone, it is time to
  /// call [enterDay].
  BoardStage(this._context, this._picture, this._flights, this._day);

  final BuildContext _context;
  final BoardFlights _flights;
  final DayChange _day;

  BoardPicture _picture;

  // The cards that are leaving, by the ids of their tasks, and which of them
  // are not seen, because their copies fly to another day.
  Map<String, HeldCard> _held = const {};
  Set<String> _away = const {};

  // The ids of the last cards that came. They may be in their places already.
  Set<String> _entering = const {};

  // Whether nothing moved since everything took its place at once.
  bool _isSettled = true;

  /// The last one it was taken to. The cards of the day of before may still be
  /// on their way out.
  BoardPicture get picture => _picture;

  /// Whether the card of the task [id] is on its way out.
  bool holds(String id) => _held.containsKey(id);

  /// What to draw now. When the reading [hasFailed], the empty columns say so.
  /// It tells [onGone] the id of each card that is not seen anymore.
  BoardScene scene({
    required bool hasFailed,
    required ValueChanged<String> onGone,
  }) {
    final (:filter, :columns, day: _) = _day.leaving ?? _picture;
    // Whatever the filter leaves out, the failure has where to be told.
    final seen =
        columns ??
        boardColumns(
          const [],
          hasFailed ? BoardFilter.empty : filter,
          categoryIds: const {},
        );
    return (
      columns: columnsWithHeld(seen, _held.values),
      emptyText: (status) => switch (columns) {
        null => hasFailed ? readFailureText : null,
        _ => emptyColumnText(status, isFiltered: filter.isActive),
      },
      isAway: _isAway,
      dressCard: (id, card) => _dressCard(id, card, onGone),
      dressNote: _day.dressNote,
    );
  }

  /// Goes to [next], moving what changed when it [mayMove].
  void goTo(BoardPicture next, BoardChange change, {required bool mayMove}) {
    switch (change) {
      case _ when !mayMove:
        settle();
      case AnotherDay(:final isLater):
        _changeDay(next, isLater: isLater);
      case _ when _day.leaving != null:
        // Only what comes in later is another one.
        break;
      case _ when _day.isAwaited:
        if (next.columns != null) {
          _bringIn(next);
        }
      case CardsMove():
        _moveCards(change, next);
      case NothingMoves() when hasSamePlaces(_picture, next):
        // What is on its way goes on: only what the cards say is new.
        break;
      case NothingMoves():
        settle();
    }
    _picture = next;
  }

  /// Ends every movement: each card takes its place at once, and the ones that
  /// were leaving are gone.
  void settle() {
    _flights.dropAll();
    _slide(Duration.zero);
    _held = const {};
    _away = const {};
    _entering = const {};
    _isSettled = true;
    _day.settle();
  }

  /// The cards of the day of before are gone: the ones of the new day come in.
  void enterDay() => _bringIn(_picture);

  /// The card of the task [id], which it [holds], is not seen anymore: the
  /// others close its room.
  void letGo(String id) {
    _slide(_motion.makeRoom);
    _held = {..._held}..remove(id);
    _away = {..._away}..remove(id);
  }

  /// Leaves the screen.
  void dispose() => _day.settle();

  TerminalMotion get _motion => TerminalTheme.of(_context).motion;

  /// The columns on the screen.
  List<BoardColumn> get _columns {
    final columns = (_day.leaving ?? _picture).columns ?? const [];
    return columnsWithHeld(columns, _held.values);
  }

  bool _isAway(String id) => _day.leaving != null || _away.contains(id);

  Widget _dressCard(String id, Widget card, ValueChanged<String> onGone) {
    return StageCard(
      id: id,
      isLeaving: holds(id) && !_away.contains(id),
      isAway: _isAway(id),
      isNew: _entering.contains(id),
      isSettled: _isSettled,
      move: _day.moveOf(id),
      onGone: () => onGone(id),
      child: card,
    );
  }

  void _changeDay(BoardPicture next, {required bool isLater}) {
    _flights.dropAll();
    _day.isLater = isLater;
    if (_day.leaving != null) {
      return;
    }
    if (placedCards(_picture.columns).isEmpty) {
      _bringIn(next);
      return;
    }
    // The ones whose copies were in the air are not seen again.
    _slide(_motion.makeRoom);
    _held = {..._held}..removeWhere((id, _) => _away.contains(id));
    _away = const {};
    _day.leave(_picture, _motion);
  }

  void _bringIn(BoardPicture picture) {
    settle();
    _day.enter(picture, _motion);
  }

  void _moveCards(CardsMove change, BoardPicture next) {
    final CardsMove(:added, :removed, :crossing, :departed) = change;
    final columns = _columns;
    final inTheAir = _flights.inTheAir;
    final flown = _flights.sendAway(departed, columns, openDay: next.day);
    // Neither one that comes back nor one that is gone goes on flying.
    _flights.drop({...added, ...removed});
    _slide(_motion.makeRoom);
    _isSettled = false;
    _entering = added;
    _day.forget();
    // One that was in the air is not seen in its place.
    final leaving = {...removed.difference(inTheAir), ...departed};
    _held = {..._held, ...heldCards(columns, leaving)}
      ..removeWhere((id, _) => added.contains(id));
    _away = _away.union(flown).difference(added);
    _flights.takeOff(
      crossing,
      columnsWithHeld(next.columns ?? const [], _held.values),
    );
  }

  /// Takes each card from where it is seen now to its next place.
  void _slide(Duration duration) => slideCards(_context, _columns, duration);
}
