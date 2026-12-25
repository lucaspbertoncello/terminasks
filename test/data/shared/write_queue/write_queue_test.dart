import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue.dart';

void main() {
  test('runs one at a time, in the order they were asked', () async {
    final queue = WriteQueue();
    final gates = [for (var i = 0; i < 3; i++) Completer<void>()];
    final events = <String>[];
    final results = [
      for (final (index, gate) in gates.indexed)
        queue.run(() async {
          events.add('start $index');
          await gate.future;
          events.add('end $index');
          return index * 10;
        }),
    ];

    // The last ones are ready first, and still wait for their turn.
    gates[2].complete();
    gates[1].complete();
    await pumpEventQueue();
    expect(events, ['start 0']);

    gates[0].complete();
    expect(await Future.wait(results), [0, 10, 20]);
    expect(events, [
      for (var i = 0; i < 3; i++) ...['start $i', 'end $i'],
    ]);
  });

  test('gives a failure to who asked, and runs the next', () async {
    final queue = WriteQueue();
    final failure = Exception('disk full');

    final failed = queue.run<void>(() async => throw failure);
    final thrown = queue.run<void>(() => throw failure);
    final next = queue.run(() async => 'saved');

    await Future.wait([
      expectLater(failed, throwsA(same(failure))),
      expectLater(thrown, throwsA(same(failure))),
      expectLater(next, completion('saved')),
    ]);
  });

  test('runs what is asked after it was empty', () async {
    final queue = WriteQueue();

    expect(await queue.run(() async => 1), 1);
    expect(await queue.run(() async => 2), 2);
  });
}
