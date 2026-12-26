import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/focused_name.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_heatmap_tools.dart';

void main() {
  testWidgets('the screen reader hears the two groups by their names, which '
      'option is chosen, and nothing of the legend', (tester) async {
    await pumpHeatmapTools(tester);

    final read = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        if (node.label.isNotEmpty) node.label,
    ];

    expect(read, [
      'Ano anterior',
      '2026',
      'Próximo ano',
      'medir',
      'feitas',
      'horas',
      'conclusão',
      'selecionar',
      'dia',
      'semana',
      'mês',
      'ano',
      'filtrar por categoria: todas',
    ]);
    for (final (part, isChosen) in [
      ('measure:done', true),
      ('measure:hours', false),
      ('unit:month', true),
      ('unit:year', false),
    ]) {
      expect(
        tester.getSemantics(toolsPart(part)),
        isSemantics(isChecked: isChosen, isInMutuallyExclusiveGroup: true),
        reason: part,
      );
    }
  });

  for (final (width, isNarrow) in [(1886.0, false), (946.0, true)]) {
    testWidgets('Tab goes through the arrows, the measures, the units and the '
        'category, at $width', (tester) async {
      await pumpHeatmapTools(tester, width: width, isNarrow: isNarrow);

      final reached = <String?>[];
      for (var step = 0; step < 10; step++) {
        await pressTab(tester);
        reached.add(focusedName());
      }

      expect(reached, [
        'Ano anterior',
        'Próximo ano',
        'feitas',
        'horas',
        'conclusão',
        'dia',
        'semana',
        'mês',
        'ano',
        'filtrar por categoria: todas',
      ]);
    });
  }
}
