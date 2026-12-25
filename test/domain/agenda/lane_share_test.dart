import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';

import '../../support/oracle/oracle_agenda.dart';
import '../../support/oracle/oracle_file.dart';

void main() {
  final packs = oracleAgenda('packs');

  test('there are 32 packs of today app to compare with', () {
    expect(packs, hasLength(32));
  });

  for (final (index, entry) in packs.indexed) {
    test('the lanes of the pack $index', () {
      final packed = packLanes([
        for (final block in oracleEntries(entry['blocks']))
          (
            item: block['id'] as String,
            span: (start: block['start'] as int, end: block['end'] as int),
          ),
      ]);

      expect(
        [
          for (final (:item, span: _, :share) in packed)
            (item, share.lane, share.laneCount, share.laneSpan),
        ],
        [
          for (final result in oracleEntries(entry['result']))
            (result['id'], result['lane'], result['lanes'], result['span']),
        ],
      );
    });
  }

  test('40 blocks with the same hours stay in the order they came', () {
    final ids = [for (var i = 39; i >= 0; i--) 'b$i'];

    final packed = packLanes([
      for (final id in ids) (item: id, span: (start: 540, end: 600)),
    ]);

    expect([for (final block in packed) block.item], ids);
    expect(
      [for (final block in packed) block.share.lane],
      [for (var i = 0; i < 40; i++) i],
    );
  });

  test('a block alone takes the whole day', () {
    final packed = packLanes([(item: 'a', span: (start: 0, end: 15))]);

    expect(packed.single.share, wholeDay);
  });
}
