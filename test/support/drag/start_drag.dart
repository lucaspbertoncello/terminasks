import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';

import '../tasks/sample_task.dart';

/// Where the card of a drag without a screen came from.
const Rect dragFrom = Rect.fromLTWH(100, 200, 400, 100);

/// Where the mouse pressed that card.
const Offset dragPress = Offset(150, 230);

/// A drag of `t1`, which was the third to do, without a screen.
({ProviderContainer container, CardDragNotifier drag}) startDrag() {
  final container = ProviderContainer.test();
  final drag = container.read(cardDragProvider.notifier);
  takeInDrag(drag);
  return (container: container, drag: drag);
}

/// Takes the card of the task [id] in [drag].
void takeInDrag(CardDragNotifier drag, {String id = 't1'}) {
  drag.start(
    sampleTask(id: id),
    from: dragFrom,
    pointer: dragPress,
    isNarrow: false,
    place: 2,
  );
}
