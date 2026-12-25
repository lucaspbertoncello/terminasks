import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';

import '../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no database until the startup gives it one', () {
    expectGivenByStartup(appDatabaseProvider);
  });
}
