import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';

void main() {
  test('nothing happens to an error until the startup says where it goes', () {
    final report = ProviderContainer.test().read(reportErrorProvider);

    expect(() => report(StateError('locked'), null), returnsNormally);
  });
}
