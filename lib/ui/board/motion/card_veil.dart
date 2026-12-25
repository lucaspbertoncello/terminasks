import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';

/// Hides a card in its place while its copy flies there.
///
/// The keyboard and the screen reader find the card already: only what is seen
/// and the mouse wait for the copy.
class CardVeil extends ConsumerWidget {
  /// Creates the veil over [child], the card of the task [id].
  const CardVeil({required this.id, required this.child, super.key});

  /// The id of the task.
  final String id;

  /// The card.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFlying = ref.watch(
      cardFlightsProvider.select(
        (flights) => flights.any((flight) => flight.task.id == id),
      ),
    );
    return Visibility(
      visible: !isFlying,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      maintainSemantics: true,
      maintainFocusability: true,
      child: child,
    );
  }
}
