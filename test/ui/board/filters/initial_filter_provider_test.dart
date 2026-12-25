import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';

import '../../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no filter until the startup gives it one', () {
    expectGivenByStartup(initialFilterProvider);
  });
}
