import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';

void main() {
  test('has no window until the startup gives it one', () {
    final container = ProviderContainer.test();

    expect(
      () => container.read(appWindowProvider),
      throwsA(
        isA<ProviderException>().having(
          (error) => error.exception,
          'exception',
          isUnimplementedError,
        ),
      ),
    );
  });
}
