import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';

/// Expects [provider] to have no value of its own: reading it fails until the
/// startup gives it one.
void expectGivenByStartup(Provider<Object?> provider) {
  final container = ProviderContainer.test();

  expect(
    () => container.read(provider),
    throwsA(
      isA<ProviderException>().having(
        (error) => error.exception,
        'exception',
        isUnimplementedError,
      ),
    ),
  );
}
