import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/day_turn_motion.dart';
import 'package:terminasks/ui/board/motion/arrival_move.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/board_flights.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/week/week_places.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What the stage of the board does when the day turns: the open cards fly to
/// the tab of the new day and, once it is open, come from there to their
/// places.
///
/// What it is asked ends in every way: when it is over, when everything takes
/// its place, and when the stage leaves the screen.
class StageTurn implements DayTurnMotion {
  /// Creates it for the stage of [_ref], whose copies are [_flights].
  StageTurn(
    this._ref,
    this._flights, {
    required this.readPicture,
    required this.mayMove,
    required this.change,
  });

  final WidgetRef _ref;
  final BoardFlights _flights;

  /// Reads what is on the stage.
  final BoardPicture Function() readPicture;

  /// Whether anybody sees what moves.
  final bool Function() mayMove;

  /// Changes what the cards do and has the stage built again.
  final void Function(VoidCallback act) change;

  // The cards whose copies flew away: the day that has them is still open.
  Set<String> _gone = const {};

  // The ones that are to come in the day that opens, in their order, and who
  // waits for them.
  List<String> _awaited = const [];
  Completer<void>? _arrival;
  Timer? _wait;

  // How each one comes, and the ones that are not in their places yet.
  Map<String, ArrivalMove> _moves = const {};
  Set<String> _onTheirWay = const {};

  @override
  Future<void> leave(List<String> ids, {required Day to}) async {
    if (!mayMove()) {
      return;
    }
    final BoardPicture(:day, :columns) = readPicture();
    final flights = _flights.takeToDay(
      ids.toSet(),
      columns ?? const <BoardColumn>[],
      openDay: day,
      to: to,
    );
    change(() => _gone = flights.keys.toSet());
    await Future.wait(flights.values);
  }

  @override
  Future<void> arrive(List<String> ids) async {
    if (!mayMove() || ids.isEmpty) {
      return;
    }
    // The ones that the last turn brought are in their places since then.
    _onTheirWay = const {};
    forget();
    _awaited = ids;
    await (_arrival = Completer<void>()).future;
  }

  /// Whether the card of the task [id] is not seen.
  bool isUnseen(String id) => _gone.contains(id) || _awaited.contains(id);

  /// Whether the card of the task [id] is out of reach: it is not seen, or is
  /// still on its way.
  bool isAway(String id) => isUnseen(id) || _onTheirWay.contains(id);

  /// Whether the turn brings the card of the task [id], and not the new day.
  bool brings(String id) => _awaited.contains(id) || _moves.containsKey(id);

  /// How the card of the task [id] comes from the tab.
  ArrivalMove? arrivalOf(String id) => _moves[id];

  /// Another day is to come: the cards that arrived with the last one leave
  /// with it. The ones asked for the new day are still to come.
  void changeDay() {
    if (_wait != null || _moves.isNotEmpty) {
      settle();
    }
  }

  /// The cards of a day begin to come in: the late ones do so a little later.
  void enterDay() {
    _gone = const {};
    if (_awaited.isNotEmpty) {
      _wait ??= Timer(
        TerminalTheme.of(_ref.context).motion.flyInDelay,
        () => change(_bringIn),
      );
    }
  }

  /// The cards that came do not come again when they go elsewhere. The ones on
  /// their way go on.
  void forget() => _moves = const {};

  /// Ends everything at once: each card is in its place.
  void settle() {
    _wait?.cancel();
    _wait = null;
    _gone = const {};
    _awaited = const [];
    _onTheirWay = const {};
    forget();
    _arrival?.complete();
    _arrival = null;
  }

  void _bringIn() {
    final BoardPicture(:day, :columns) = readPicture();
    final shown = {for (final card in placedCards(columns)) card.id};
    final late = _awaited.where(shown.contains).toList();
    if (late.isEmpty) {
      settle();
      return;
    }
    final step = TerminalTheme.of(_ref.context).motion.flyInStep;
    _wait = null;
    _awaited = const [];
    _onTheirWay = late.toSet();
    _moves = {
      for (final (index, id) in late.indexed)
        id: ArrivalMove(
          from: placeOfDay(day),
          delay: step * index,
          onLand: ({required isInPlace}) => _land(id, isInPlace: isInPlace),
        ),
    };
  }

  /// The card of the task [id] is in its place, which is heard, or went away
  /// before that.
  void _land(String id, {required bool isInPlace}) {
    if (!_onTheirWay.contains(id)) {
      return;
    }
    if (isInPlace) {
      _ref.read(playSoundProvider)(AppSound.lateArrival);
    }
    change(() => _onTheirWay = {..._onTheirWay}..remove(id));
    if (_onTheirWay.isEmpty) {
      _arrival?.complete();
      _arrival = null;
    }
  }
}
