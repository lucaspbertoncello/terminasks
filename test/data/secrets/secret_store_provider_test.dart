import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';

import '../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no vault until the startup gives it one', () {
    expectGivenByStartup(secretStoreProvider);
  });
}
