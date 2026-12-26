import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/drag/card_drag.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';

import '../../../support/tasks/sample_task.dart';

const Rect _from = Rect.fromLTWH(100, 200, 400, 100);
const Offset _press = Offset(150, 230);

/// A drag of `t1`, which was the third to do.
({ProviderContainer container, CardDragNotifier drag}) _start() {
  final container = ProviderContainer.test();
  final drag = container.read(cardDragProvider.notifier)
    ..start(
      sampleTask(),
      from: _from,
      pointer: _press,
      isNarrow: false,
      place: 2,
    );
  return (container: container, drag: drag);
}

void main() {
  test('it begins in its place, held by the point that was pressed', () {
    final (:container, :drag) = _start();

    expect(container.read(cardDragProvider), (
      task: sampleTask(),
      from: _from,
      grab: const Offset(50, 30),
      isNarrow: false,
      over: TaskStatus.todo,
      place: 2,
      isFalling: false,
    ));
    expect(drag.pointer.value, _press);
    expect(drag.isAtOrigin(), isTrue);
  });

  test('the mouse that moves changes nothing but where it is, and another '
      'place changes the drag once', () {
    final (:container, :drag) = _start();
    final changes = <CardDrag?>[];
    container.listen(cardDragProvider, (_, now) => changes.add(now));

    drag.moveTo(const Offset(300, 300));
    expect(drag.pointer.value, const Offset(300, 300));
    drag.aimAt(TaskStatus.todo, 2);
    expect(changes, isEmpty);

    drag
      ..aimAt(TaskStatus.doing, 0)
      ..aimAt(TaskStatus.doing, 0);
    expect(changes, hasLength(1));
    expect(changes.single?.over, TaskStatus.doing);
    expect(drag.isAtOrigin(), isFalse);
  });

  test('only one card is dragged at a time', () {
    final (:container, :drag) = _start();

    drag.start(
      sampleTask(id: 't2'),
      from: _from,
      pointer: Offset.zero,
      isNarrow: true,
      place: 0,
    );

    expect(container.read(cardDragProvider)?.task.id, 't1');
    expect(drag.pointer.value, _press);
  });

  for (final (name, finish) in [
    (
      'landed and then answered',
      (CardDragNotifier drag) => [
        drag.end,
        () => drag.answer(sampleTask(id: 'saved')),
      ],
    ),
    (
      'answered and then landed',
      (CardDragNotifier drag) => [
        () => drag.answer(sampleTask(id: 'saved')),
        drag.end,
      ],
    ),
  ]) {
    test('a card that was dropped is back once it $name', () {
      final (:container, :drag) = _start();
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
    });
  }

  test('one that is cancelled goes to its place, and is back once it lands '
      'there, with nothing saved', () {
    final (:container, :drag) = _start();
    drag
      ..aimAt(TaskStatus.done, 1)
      ..cancel();

    final falling = container.read(cardDragProvider);
    expect((falling?.over, falling?.place), (TaskStatus.todo, 2));
    expect(falling?.isFalling, isTrue);
    drag.end();

    expect(container.read(cardDragProvider), isNull);
    expect(drag.lastSaved(), isNull);
  });

  test('once it falls, neither the mouse nor another end counts', () {
    final (:container, :drag) = _start();
    drag
      ..aimAt(TaskStatus.done, 1)
      ..drop();
    final falling = container.read(cardDragProvider);

    drag
      ..moveTo(Offset.zero)
      ..aimAt(TaskStatus.doing, 0)
      ..cancel();

    expect(container.read(cardDragProvider), falling);
    expect(drag.pointer.value, _press);
  });

  for (final (name, column, place, isFalling, over, origin) in [
    ('above both', TaskStatus.todo, 0, false, 0, 1),
    ('above where it came from only', TaskStatus.todo, 1, false, 1, 1),
    ('below both', TaskStatus.todo, 2, false, 1, 2),
    ('of another column', TaskStatus.done, 0, false, 1, 2),
    ('above it, while it falls', TaskStatus.todo, 0, true, 0, null),
  ]) {
    test('a card $name that goes away takes along only what is below it', () {
      final (:container, :drag) = _start();
      drag.aimAt(TaskStatus.todo, 1);
      if (isFalling) {
        drag.drop();
      }

      drag.closeRoom(column, place);
      expect(container.read(cardDragProvider)?.place, over);

      drag.cancel();
      expect(container.read(cardDragProvider)?.place, origin ?? over);
    });
  }

  test('a copy that says that it landed does not end a drag in the hand', () {
    final (:container, :drag) = _start();

    drag.end();

    expect(container.read(cardDragProvider), isNotNull);
  });

  test('the board that leaves the screen takes the drag along, also after the '
      'app is gone', () {
    final (:container, :drag) = _start();

    drag.forget();
    expect(container.read(cardDragProvider), isNull);

    container.dispose();
    expect(drag.forget, returnsNormally);
  });
}
