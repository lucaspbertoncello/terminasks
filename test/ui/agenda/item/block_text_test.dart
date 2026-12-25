import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/agenda/item/block_text.dart';

import '../../../support/oracle/oracle_agenda.dart';
import '../../../support/oracle/oracle_file.dart';

void main() {
  test('the text of each block is laid as today', () {
    final blocks = [
      for (final week in oracleAgenda('weeks'))
        for (final day in oracleEntries(week['days']))
          for (final block in oracleEntries(day['blocks']))
            if (block['kind'] == 'block') block,
    ];
    expect(blocks, isNotEmpty);

    for (final block in blocks) {
      expect(blockText((block['height'] as num).toDouble()), (
        isShort: block['isShort'],
        lines: block['lines'],
      ), reason: '$block');
    }
  });

  test('a block of 30 px is short, and one of 31 is not', () {
    expect(blockText(30), (isShort: true, lines: 1));
    expect(blockText(31), (isShort: false, lines: 1));
  });

  test('each 17 px are a line more', () {
    expect(blockText(40), (isShort: false, lines: 2));
  });
}
