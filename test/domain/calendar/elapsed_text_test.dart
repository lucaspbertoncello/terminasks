import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/elapsed_text.dart';

import '../../support/oracle/oracle_file.dart';

void main() {
  final rules = readOracleFile('day_rules.json') as Map<String, Object?>;
  final cases = oracleEntries(rules['elapsed']);

  test('there are 18 spans of today app to compare with', () {
    expect(cases, hasLength(18));
  });

  for (final (index, entry) in cases.indexed) {
    test('elapsed $index: ${entry['from']} to ${entry['to']}', () {
      final from = oracleDay(entry['from']);
      final to = oracleDay(entry['to']);

      expect(elapsedText(from, to), entry['text']);
    });
  }
}
