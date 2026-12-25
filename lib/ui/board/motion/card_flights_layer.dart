import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/flying_card.dart';

/// Where the copies of the cards fly, over the board. It has to fill the
/// window.
///
/// Neither the mouse, nor the keyboard, nor the screen reader finds them.
class CardFlightsLayer extends ConsumerWidget {
  /// Creates the layer.
  const CardFlightsLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flights = ref.watch(cardFlightsProvider);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ExcludeFocus(
          // The button of a card has a tooltip, which is built only inside one.
          child: Overlay.wrap(
            child: Stack(
              fit: StackFit.expand,
              children: [
                for (final flight in flights)
                  FlyingCard(
                    // Another flight of the task goes on with the same copy.
                    key: ValueKey(flight.task.id),
                    flight: flight,
                    onLand: () =>
                        ref.read(cardFlightsProvider.notifier).land(flight.id),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
