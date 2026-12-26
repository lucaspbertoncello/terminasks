import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/pump/pump_heatmap_detail.dart';

List<String> _read(WidgetTester tester) {
  return [
    for (final node in tester.semantics.simulatedAccessibilityTraversal())
      if (node.label.isNotEmpty) node.label,
  ];
}

const HeatChoice _byDay = HeatChoice(unit: HeatUnit.day);

void main() {
  testWidgets('each number and each count is read whole, and no bar is', (
    tester,
  ) async {
    await pumpHeatmapDetail(tester, measuredHeatmap());

    expect(_read(tester), [
      'dezembro de 2026',
      'abrir no quadro',
      'resumo',
      'feitas: 42 de 88',
      'conclusão: 48%',
      'horas: 22h15',
      'dias ativos: 22 de 31',
      'melhor dia: sex 11/12 4 feitas',
      'sequência: 18 dias maior do ano: 26',
      'por categoria',
      '+trabalho: 13',
      '+estudo: 10',
      '+saúde: 8',
      '+clientes: 4',
      '+pessoal: 4',
      'sem categoria: 3',
      'por dia da semana',
      'segunda: 9',
      'terça: 7',
      'quarta: 6',
      'quinta: 6',
      'sexta: 7',
      'sábado: 3',
      'domingo: 4',
    ]);
  });

  testWidgets('the title and the names of the sections are headings', (
    tester,
  ) async {
    await pumpHeatmapDetail(tester, measuredHeatmap());

    for (final label in [
      'dezembro de 2026',
      'resumo',
      'por categoria',
      'por dia da semana',
    ]) {
      expect(
        find.semantics.byLabel(label),
        isSemantics(label: label, isHeader: true),
      );
    }
  });

  testWidgets('a day of today says so, and each task says whether it is done', (
    tester,
  ) async {
    await pumpHeatmapDetail(tester, measuredHeatmap(choice: _byDay));

    final read = _read(tester);

    expect(read.first, 'quinta-feira, 24 de dezembro hoje');
    expect(read, contains('tarefas do dia'));
    expect(read, contains('feita: Mandar o comprovante da matrícula'));
    expect(read, contains('por fazer: Nadar'));
  });
}
