import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/shared/plain_text/plain_text.dart';

import '../../../support/oracle/oracle_file.dart';

void main() {
  final rules = readOracleFile('category_rules.json') as Map<String, Object?>;
  final letters =
      (rules['letters'] as List<Object?>).single as Map<String, Object?>;
  final from = (letters['from'] as String).split('');
  final to = (letters['to'] as String).split('|');

  test('there are 192 letters of today app to compare with', () {
    expect(from, hasLength(192));
    expect(to, hasLength(192));
  });

  for (var index = 0; index < from.length; index++) {
    final letter = from[index];

    test('letters $index: $letter becomes ${to[index]}', () {
      expect(plainText(letter), to[index]);
    });
  }

  test('drops an accent that was typed apart from its letter', () {
    expect(plainText('e\u0301'), 'e');
    expect(plainText('Sa\u0303o'), 'sao');
  });

  test('drops the first and the last of the loose accents', () {
    expect(plainText('a\u0300b\u036f'), 'ab');
  });

  test('keeps a letter that is out of the table', () {
    expect(plainText('ж'), 'ж');
  });

  test('lowers the case and drops the spaces at the ends only', () {
    expect(plainText('  Horta  Comunitária '), 'horta  comunitaria');
  });
}
