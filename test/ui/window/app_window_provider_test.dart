import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';

import '../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no window until the startup gives it one', () {
    expectGivenByStartup(appWindowProvider);
  });
}
