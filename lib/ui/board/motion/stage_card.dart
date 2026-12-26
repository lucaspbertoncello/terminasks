import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/motion/arrival_move.dart';
import 'package:terminasks/ui/board/motion/card_arrival.dart';
import 'package:terminasks/ui/board/motion/card_entrance.dart';
import 'package:terminasks/ui/board/motion/card_exit.dart';
import 'package:terminasks/ui/board/motion/card_veil.dart';
import 'package:terminasks/ui/board/motion/day_change_motion.dart';
import 'package:terminasks/ui/board/motion/day_move.dart';

/// A card on the stage of the board, with everything that may move or hide it
/// around it, so that it keeps its state from one movement to the next.
class StageCard extends StatelessWidget {
  /// Puts [child], the card of the task [id], on the stage.
  const StageCard({
    required this.id,
    required this.isLeaving,
    required this.isAway,
    required this.isNew,
    required this.isSettled,
    required this.move,
    required this.isUnseen,
    required this.arrival,
    required this.onGone,
    required this.child,
    super.key,
  });

  /// The id of the task.
  final String id;

  /// Whether it fades on its way out.
  final bool isLeaving;

  /// Whether something else takes it away, or its day.
  final bool isAway;

  /// Whether it comes in, once the others make room for it.
  final bool isNew;

  /// Whether, with nothing else to do, it is in its place at once.
  final bool isSettled;

  /// What it does when another day opens.
  final DayMove? move;

  /// Whether it is not seen: the turn of the day took it, or is yet to bring
  /// it.
  final bool isUnseen;

  /// How it comes when the day turned.
  final ArrivalMove? arrival;

  /// Tells that it is not seen anymore, after it faded.
  final VoidCallback onGone;

  /// The card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CardExit(
      isLeaving: isLeaving,
      isAway: isAway,
      isSettled: isSettled,
      onGone: onGone,
      child: CardEntrance(
        isNew: isNew,
        isSettled: isSettled,
        child: DayChangeMotion(
          move: move,
          isSettled: isSettled,
          child: CardArrival(
            id: id,
            move: arrival,
            isSettled: isSettled,
            child: CardVeil(id: id, isUnseen: isUnseen, child: child),
          ),
        ),
      ),
    );
  }
}
