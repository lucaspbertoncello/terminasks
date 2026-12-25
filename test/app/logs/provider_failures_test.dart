import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/logs/provider_failures.dart';

import '../../support/fakes/recorded_errors.dart';

final StateError _error = StateError('locked');
final StackTrace _stack = StackTrace.fromString(
  '#0 here (package:terminasks/here.dart:1:1)',
);

final Provider<int> _failing = Provider(
  (ref) => Error.throwWithStackTrace(_error, _stack),
);

void main() {
  late RecordedErrors errors;
  late ProviderContainer container;

  setUp(() {
    errors = RecordedErrors();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      observers: [ProviderFailures(errors.report)],
    );
  });

  test('a provider that fails is told, with its stack', () {
    expect(() => container.read(_failing), throwsA(anything));

    expect(errors.all, [(_error, _stack)]);
  });

  test('a followed read that fails is told each time it does', () async {
    final rows = StreamController<int>();
    addTearDown(rows.close);
    container.listen(StreamProvider((ref) => rows.stream), (_, _) {});
    rows.add(1);
    await pumpEventQueue();
    expect(errors.all, isEmpty);

    final other = StateError('no disk');
    rows
      ..addError(_error, _stack)
      ..add(2)
      ..addError(other, _stack);
    await pumpEventQueue();

    expect(errors.all, [(_error, _stack), (other, _stack)]);
  });

  test('reads that fail inside a library say which each one is, without what '
      'was asked of it', () async {
    final stack = StackTrace.fromString('#0 query (package:drift/query.dart)');
    final titles = StreamProvider.family<String, String>(
      (ref, title) => Stream.error(_error, stack),
    );
    container
      ..listen(StreamProvider<int>((ref) => Stream.error(_error, stack)), _skip)
      ..listen(titles('secret'), _skip);
    await pumpEventQueue();

    expect(errors.errors, [_error, _error]);
    expect(
      [for (final (_, told) in errors.all) '$told'],
      ['StreamProvider<int>\n$stack', 'StreamProvider<String>\n$stack'],
    );
  });

  test('one that fails because of another is not told again', () {
    final dependent = Provider((ref) => ref.watch(_failing) + 1);
    expect(() => container.read(dependent), throwsA(anything));

    expect(errors.all, [(_error, _stack)]);
  });
}

void _skip(Object? previous, Object? next) {}
