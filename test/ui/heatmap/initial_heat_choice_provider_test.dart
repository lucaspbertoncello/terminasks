import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/heatmap/initial_heat_choice_provider.dart';

import '../../support/providers/expect_given_by_startup.dart';

void main() {
  test('has no choice until the startup gives it one', () {
    expectGivenByStartup(initialHeatChoiceProvider);
  });
}
