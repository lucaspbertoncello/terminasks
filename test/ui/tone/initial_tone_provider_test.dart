import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';

import '../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no tone until the startup gives it one', () {
    expectGivenByStartup(initialToneProvider);
  });
}
