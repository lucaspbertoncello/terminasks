import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';

import '../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no clock until the startup gives it one', () {
    expectGivenByStartup(readNowProvider);
  });
}
