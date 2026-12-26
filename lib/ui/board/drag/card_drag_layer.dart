import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/drag/dragged_card.dart';

/// Where the copy of the card that is dragged goes along with the mouse, over
/// the board. It has to fill the window.
///
/// The mouse goes through it, and has a closed hand meanwhile. Neither the
/// keyboard nor the screen reader finds the copy.
class CardDragLayer extends ConsumerWidget {
  /// Creates the layer.
  const CardDragLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Not the place it goes to, which changes along the way.
    final dragged = ref.watch(
      cardDragProvider.select<DraggedCardLook?>(
        (drag) => drag == null
            ? null
            : (
                task: drag.task,
                from: drag.from,
                grab: drag.grab,
                isNarrow: drag.isNarrow,
                isFalling: drag.isFalling,
              ),
      ),
    );
    if (dragged == null) {
      return const SizedBox.shrink();
    }
    final notifier = ref.read(cardDragProvider.notifier);
    return Stack(
      fit: StackFit.expand,
      children: [
        const MouseRegion(
          cursor: SystemMouseCursors.grabbing,
          opaque: false,
          hitTestBehavior: HitTestBehavior.translucent,
        ),
        IgnorePointer(
          child: ExcludeSemantics(
            child: ExcludeFocus(
              // The button of a card has a tooltip, which is built only inside
              // one.
              child: Overlay.wrap(
                child: DraggedCard(
                  look: dragged,
                  pointer: notifier.pointer,
                  onLand: notifier.end,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
