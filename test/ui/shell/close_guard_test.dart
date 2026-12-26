import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/shell/close_guard.dart';

import '../../support/platform/ask_to_close.dart';

const List<AppExitResponse> _mayEnd = [AppExitResponse.exit];
const Widget _guard = CloseGuard(child: SizedBox());

void main() {
  testWidgets('with nothing being saved, the app ends at once', (tester) async {
    await _pumpGuard(tester);

    final answers = askToClose(tester);
    await tester.pump();

    expect(answers, _mayEnd);
  });

  for (final (name, end) in <(String, void Function(Completer<void>))>[
    ('ends', (write) => write.complete()),
    ('fails', (write) => write.completeError(Exception('disk full'))),
  ]) {
    testWidgets('the app ends only after the last write $name', (tester) async {
      final queue = await _pumpGuard(tester);
      final first = Completer<void>();
      final last = Completer<void>();
      queue.run(() => first.future).ignore();
      queue.run(() => last.future).ignore();

      final answers = askToClose(tester);
      await tester.pump(const Duration(milliseconds: 500));
      first.complete();
      await tester.pump(const Duration(milliseconds: 500));
      expect(answers, isEmpty);

      end(last);
      await tester.pump();
      expect(answers, _mayEnd);
    });
  }

  testWidgets('a write that never ends holds the app for 2 s', (tester) async {
    final queue = await _pumpGuard(tester);
    unawaited(queue.run(() => Completer<void>().future));

    final answers = askToClose(tester);
    await tester.pump(const Duration(milliseconds: 1999));
    expect(answers, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(answers, _mayEnd);
  });

  testWidgets('closing again does not make the app wait longer', (
    tester,
  ) async {
    final queue = await _pumpGuard(tester);
    unawaited(queue.run(() => Completer<void>().future));

    final first = askToClose(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    final second = askToClose(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(first, _mayEnd);
    expect(second, _mayEnd);
  });

  testWidgets('a write asked after closing does not hold the app', (
    tester,
  ) async {
    final queue = await _pumpGuard(tester);
    final before = Completer<void>();
    unawaited(queue.run(() => before.future));

    final answers = askToClose(tester);
    await tester.pump();
    unawaited(queue.run(() => Completer<void>().future));
    before.complete();
    await tester.pump();

    expect(answers, _mayEnd);
  });

  testWidgets('an error while waiting is told, and the app ends', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          writeQueueProvider.overrideWith((_) => throw StateError('no queue')),
        ],
        child: _guard,
      ),
    );
    // Somebody already asked for the queue: with none, nothing is waited for.
    expect(
      () => tester.container().read(writeQueueProvider),
      throwsA(anything),
    );

    final answers = askToClose(tester);
    await tester.pump();

    expect(tester.takeException(), isNotNull);
    expect(answers, _mayEnd);
  });

  testWidgets('off the screen, it holds nothing', (tester) async {
    final queue = await _pumpGuard(tester);
    unawaited(queue.run(() => Completer<void>().future));
    await tester.pumpWidget(const SizedBox());

    final answers = askToClose(tester);
    await tester.pump();

    expect(answers, _mayEnd);
  });
}

/// Shows the guard, and gives the queue of writes it waits for.
Future<WriteQueue> _pumpGuard(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: _guard));
  return tester.container().read(writeQueueProvider);
}
