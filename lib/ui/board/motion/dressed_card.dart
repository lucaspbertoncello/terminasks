import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/motion/card_arrivals.dart';
import 'package:terminasks/ui/board/motion/card_entrance.dart';
import 'package:terminasks/ui/board/motion/card_exit.dart';
import 'package:terminasks/ui/board/motion/card_veil.dart';

/// What moves or hides a card in its place on the board. It is the same before,
/// during and after a movement, so the card keeps its state.
class DressedCard extends StatelessWidget {
  /// Dresses [child], the card of the task [id].
  const DressedCard({
    required this.id,
    required this.arrivals,
    required this.isLeaving,
    required this.isSettled,
    required this.onGone,
    required this.child,
    super.key,
  });

  /// The id of the task.
  final String id;

  /// The last cards that came.
  final CardArrivals arrivals;

  /// Whether the card is on its way out.
  final bool isLeaving;

  /// Whether the card takes its place at once.
  final bool isSettled;

  /// Tells that a card on its way out is not seen anymore.
  final VoidCallback onGone;

  /// The card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CardExit(
      isLeaving: isLeaving,
      isSettled: isSettled,
      onGone: onGone,
      child: CardEntrance(
        isNew: arrivals.has(id),
        boardPlace: arrivals.placeOf(id),
        isSettled: isSettled,
        child: CardVeil(id: id, child: child),
      ),
    );
  }
}
