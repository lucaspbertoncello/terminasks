import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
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
  /// Creates it with [picture], with nothing moving, in the [_context] of the
  /// stage. When [_day] tells that the cards of a day are gone, it is time to
  /// call [enterDay].
  BoardStage(this._context, this.picture, this._flights, this._day);

  final BuildContext _context;
  final BoardFlights _flights;
  final DayChange _day;

  /// The last one it was taken to: the day of before may still be leaving.
  BoardPicture picture;

  // The cards that are leaving, by the ids of their tasks, and the ones not
  // seen, because their copies fly to another day.
  Map<String, HeldCard> _held = const {};
  Set<String> _away = const {};

  // The ids of the last cards that came. They may be in their places already.
  Set<String> _entering = const {};

  // Whether nothing moved since everything took its place.
  bool _isSettled = true;

  /// Whether the card of the task [id] is on its way out.
  bool holds(String id) => _held.containsKey(id);

  /// What to draw now: with [hasFailed], the empty columns say so. It tells
  /// [onGone] the id of each card that is not seen anymore.
  BoardScene scene({
    required bool hasFailed,
    required ValueChanged<String> onGone,
  }) {
    final shown = _day.leaving ?? picture;
    return (
      columns: columnsWithHeld(
        shown.columns ?? emptyColumns(shown, hasFailed: hasFailed),
        _held.values,
      ),
      emptyText: (status) => emptyNote(shown, status, hasFailed: hasFailed),
      isAway: _isAway,
      dressCard: (id, card) => _dressCard(id, card, onGone),
      dressNote: _day.dressNote,
      placeholder: null,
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
      case NothingMoves() when hasSamePlaces(picture, next):
        // What is on its way goes on: only what the cards say is new.
        break;
      case NothingMoves():
        settle();
    }
    picture = next;
  }

  /// Ends every movement: each card is in its place, or is gone if it left.
  void settle() {
    _settleCards();
    _day.settle();
  }

  void _settleCards() {
    _flights.dropAll();
    _slide(Duration.zero);
    _held = const {};
    _away = const {};
    _entering = const {};
    _isSettled = true;
  }

  /// The cards of the day of before are gone: the ones of the new day come in.
  void enterDay() => _bringIn(picture);

  /// The cards that came do not come in again when a hand takes them elsewhere.
  void forgetEntrances() {
    _entering = const {};
    _day.forget();
  }

  /// The card of [id], which it [holds], is not seen anymore: its room closes.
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
    final columns = (_day.leaving ?? picture).columns ?? const [];
    return columnsWithHeld(columns, _held.values);
  }

  bool _isAway(String id) => _day.isAway(id) || _away.contains(id);

  Widget _dressCard(String id, Widget card, ValueChanged<String> onGone) {
    return StageCard(
      id: id,
      isLeaving: holds(id) && !_away.contains(id),
      isAway: _isAway(id),
      isNew: _entering.contains(id),
      isSettled: _isSettled,
      move: _day.moveOf(id),
      isUnseen: _day.turn.isUnseen(id),
      arrival: _day.turn.arrivalOf(id),
      onGone: () => onGone(id),
      child: card,
    );
  }

  void _changeDay(BoardPicture next, {required bool isLater}) {
    _day.turn.changeDay();
    _flights.dropAll();
    _day.isLater = isLater;
    if (_day.leaving != null) {
      return;
    }
    if (placedCards(picture.columns).isEmpty) {
      _bringIn(next);
      return;
    }
    // The ones whose copies were in the air are not seen again.
    _slide(_motion.makeRoom);
    _held = {..._held}..removeWhere((id, _) => _away.contains(id));
    _away = const {};
    _day.leave(picture, _motion);
  }

  void _bringIn(BoardPicture picture) {
    _settleCards();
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
    forgetEntrances();
    _entering = added;
    // One that was in the air is not seen in its place.
    final leaving = {...removed.difference(inTheAir), ...departed};
    _held = {..._held, ...heldCards(columns, leaving)}
      ..removeWhere((id, _) => added.contains(id));
    _away = _away.union(flown).difference(added);
    _flights.takeOff(
      crossing,
      from: columns,
      to: columnsWithHeld(next.columns ?? const [], _held.values),
    );
  }

  /// Takes each card from where it is seen now to its next place.
  void _slide(Duration duration) => slideCards(_context, _columns, duration);
}
