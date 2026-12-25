import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';

import '../../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no day until the startup gives it one', () {
    expectGivenByStartup(initialTodayProvider);
  });
}
