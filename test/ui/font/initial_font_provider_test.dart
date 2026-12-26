import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';

import '../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no font until the startup gives it one', () {
    expectGivenByStartup(initialFontProvider);
  });
}
