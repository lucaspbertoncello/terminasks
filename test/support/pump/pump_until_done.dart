import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// More turns than any action of a test takes.
const int _manyTurns = 1000;

/// Waits for what [act] gives, with the clock of the test standing still.
Future<T> pumpUntilDone<T>(
  WidgetTester tester,
  Future<T> Function() act,
) async {
  final results = <T>[];
  unawaited(act().then(results.add));
  for (var turn = 0; turn < _manyTurns && results.isEmpty; turn++) {
    await tester.pump(Duration.zero);
  }
  return results.single;
}
