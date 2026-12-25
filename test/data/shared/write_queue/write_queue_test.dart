import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue.dart';

import '../../../support/fakes/recorded_errors.dart';

void main() {
  test('runs one at a time, in the order they were asked', () async {
    final queue = WriteQueue(report: RecordedErrors().report);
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
    final queue = WriteQueue(report: RecordedErrors().report);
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

  test(
    'tells of a write that fails, and still gives it to who asked',
    () async {
      final errors = RecordedErrors();
      final queue = WriteQueue(report: errors.report);
      final failure = Exception('disk full');
      final stack = StackTrace.fromString('#0 here');

      await queue.run(() async => 'saved');
      expect(errors.all, isEmpty);

      await expectLater(
        queue.run<void>(() => Future.error(failure, stack)),
        throwsA(same(failure)),
      );
      expect(errors.all, [(failure, stack)]);
    },
  );

  test('runs what is asked after it was empty', () async {
    final queue = WriteQueue(report: RecordedErrors().report);

    expect(await queue.run(() async => 1), 1);
    expect(await queue.run(() async => 2), 2);
  });

  group('settled', () {
    test('is done at once when nothing was asked', () async {
      var isSettled = false;
      unawaited(
        WriteQueue(report: RecordedErrors().report).settled
            .then((_) => isSettled = true),
      );

      await pumpEventQueue();

      expect(isSettled, isTrue);
    });

    test('waits for the last write asked, also when one fails', () async {
      final queue = WriteQueue(report: RecordedErrors().report);
      final gates = [for (var i = 0; i < 3; i++) Completer<void>()];
      for (final gate in gates) {
        queue.run(() => gate.future).ignore();
      }
      var isSettled = false;
      unawaited(queue.settled.then((_) => isSettled = true));

      gates[0].complete();
      gates[1].completeError(Exception('disk full'));
      await pumpEventQueue();
      expect(isSettled, isFalse);

      gates[2].complete();
      await pumpEventQueue();
      expect(isSettled, isTrue);
    });

    test('is no error when the last write fails', () async {
      final queue = WriteQueue(report: RecordedErrors().report);
      queue.run<void>(() async => throw Exception('disk full')).ignore();

      await expectLater(queue.settled, completes);
    });

    test('does not wait for a write asked after it', () async {
      final queue = WriteQueue(report: RecordedErrors().report);
      final before = Completer<void>();
      unawaited(queue.run(() => before.future));
      var isSettled = false;
      unawaited(queue.settled.then((_) => isSettled = true));
      unawaited(queue.run(() => Completer<void>().future));

      await pumpEventQueue();
      expect(isSettled, isFalse);

      before.complete();
      await pumpEventQueue();
      expect(isSettled, isTrue);
    });
  });
}
