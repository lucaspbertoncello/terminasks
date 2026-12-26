import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_dragging_provider.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/agenda/resize/agenda_resize_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';

import '../../support/database/board_with_settings.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  test('something of the agenda is dragged while a block is, and while its '
      'size is', () async {
    final (container, _) = await boardWithSettings();
    expect(container.read(agendaDraggingProvider), isFalse);

    final block = container.read(agendaDragProvider.notifier)
      ..start(
        sampleTask(),
        from: (start: 540, end: 600),
        day: Day(2026, 12, 24),
        isStretching: false,
      );
    expect(container.read(agendaDraggingProvider), isTrue);
    block.cancel();
    expect(container.read(agendaDraggingProvider), isFalse);

    final size = container.read(agendaResizeProvider.notifier)..start();
    expect(container.read(agendaDraggingProvider), isTrue);
    size.end(hasChanged: false);
    expect(container.read(agendaDraggingProvider), isFalse);
  });

  test('a card of the board is not of the agenda', () async {
    final (container, _) = await boardWithSettings();
    container
        .read(cardDragProvider.notifier)
        .start(
          sampleTask(),
          from: Rect.zero,
          pointer: Offset.zero,
          isNarrow: false,
          place: 0,
        );

    expect(container.read(agendaDraggingProvider), isFalse);
  });
}
