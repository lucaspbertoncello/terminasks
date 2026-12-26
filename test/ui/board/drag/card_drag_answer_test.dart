import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';

import '../../../support/drag/start_drag.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  for (final (name, finish) in [
    (
      'landed and then answered',
      (CardDragNotifier drag) => [
        drag.end,
        () => drag.answer(sampleTask(id: 'saved'), isRefused: false),
      ],
    ),
    (
      'answered and then landed',
      (CardDragNotifier drag) => [
        () => drag.answer(sampleTask(id: 'saved'), isRefused: false),
        drag.end,
      ],
    ),
  ]) {
    test('a card that was dropped is back once it $name', () {
      final (:container, :drag) = startDrag();
      drag
        ..aimAt(TaskStatus.done, 1)
        ..drop();
      expect(container.read(cardDragProvider)?.isFalling, isTrue);
      final [first, second] = finish(drag);

      first();
      expect(container.read(cardDragProvider)?.over, TaskStatus.done);
      second();

      expect(container.read(cardDragProvider), isNull);
      expect(drag.lastSaved()?.id, 'saved');
      expect(drag.wasRefused(), isFalse);
    });
  }

  for (final isRefused in [true, false]) {
    test('with nothing saved, it tells whether that was refused: $isRefused, '
        'until the next one is taken', () {
      final (container: _, :drag) = startDrag();
      drag
        ..aimAt(TaskStatus.done, 1)
        ..drop()
        ..answer(null, isRefused: isRefused)
        ..end();
      expect(drag.lastSaved(), isNull);
      expect(drag.wasRefused(), isRefused);

      takeInDrag(drag);
      expect(drag.wasRefused(), isFalse);
    });
  }
}
