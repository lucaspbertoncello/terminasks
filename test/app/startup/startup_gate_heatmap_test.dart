import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';

import '../../support/pump/pump_gate.dart';

void main() {
  testWidgets('hands the saved choice of the heatmap to the app', (
    tester,
  ) async {
    const saved = HeatChoice(measure: HeatMeasure.rate, unit: HeatUnit.year);

    await pumpGate(tester, first: readyStartup(heatChoice: saved));

    expect(tester.container().read(heatChoiceProvider), saved);
  });
}
