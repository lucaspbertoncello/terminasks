import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/elapsed_text.dart';

import '../../support/oracle_file.dart';

void main() {
  final rules = readOracleFile('day_rules.json') as Map<String, Object?>;
  final cases = (rules['elapsed'] as List<Object?>)
      .cast<Map<String, Object?>>();

  test('there are 18 spans of today app to compare with', () {
    expect(cases, hasLength(18));
  });

  for (final (index, entry) in cases.indexed) {
    test('elapsed $index: ${entry['from']} to ${entry['to']}', () {
      final from = Day.tryParse(entry['from'] as String)!;
      final to = Day.tryParse(entry['to'] as String)!;

      expect(elapsedText(from, to), entry['text']);
    });
  }
}
