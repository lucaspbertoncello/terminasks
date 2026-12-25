import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/motion/asks_for_less_motion_provider.dart';

import '../../support/providers/expect_given_by_startup.dart';

void main() {
  test('asks no system until the startup gives it one', () {
    expectGivenByStartup(asksForLessMotionProvider);
  });
}
