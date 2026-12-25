import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_heatmap.dart';

void main() {
  test('each unit has its code and its name on screen', () {
    expect(
      [for (final unit in HeatUnit.values) (unit.code, unit.label)],
      [('day', 'dia'), ('week', 'semana'), ('month', 'mês'), ('year', 'ano')],
    );
  });

  test('each unit covers the stretch of today app', () {
    final cases = oracleHeat('ranges');

    expect(cases, hasLength(28));
    for (final entry in cases) {
      final unit = HeatUnit.values.byName(entry['unit'] as String);
      final [first, last] = entry['range'] as List<Object?>;

      expect(unit.stretchOf(oracleDay(entry['day'])), (
        first: oracleDay(first),
        last: oracleDay(last),
      ), reason: '${entry['unit']} of ${entry['day']}');
    }
  });
}
