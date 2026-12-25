import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/hero/digit_shapes.dart';

import '../../../support/oracle/oracle_file.dart';

// The corners of a cell of 8 px.
const Offset _topLeft = Offset.zero;
const Offset _topRight = Offset(8, 0);
const Offset _bottomLeft = Offset(0, 8);
const Offset _bottomRight = Offset(8, 8);
const List<Offset> _square = [_topLeft, _topRight, _bottomRight, _bottomLeft];

void main() {
  final today = readOracleFile('date_digits.json') as Map<String, Object?>;

  test('a cell and the gap after it are those of today', () {
    expect(digitCell, today['cell']);
    expect(digitGap, today['gap']);
  });

  test('the ten digits have the shapes of today', () {
    final glyphs = oracleEntries(today['glyphs']);

    expect(glyphs.map((glyph) => glyph['digit']), [
      for (var digit = 0; digit < 10; digit++) '$digit',
    ]);
    expect(digitRows, [for (final glyph in glyphs) glyph['rows']]);
  });

  test('a full cell is a square and an empty one is nothing', () {
    expect(cellCorners('#'), _square);
    expect(cellCorners('.'), isEmpty);
  });

  for (final (code, missing) in [
    ('r', _topLeft),
    ('q', _topRight),
    ('L', _bottomLeft),
    ('J', _bottomRight),
  ]) {
    test('$code is a square without one corner, cut along the diagonal', () {
      expect(
        cellCorners(code),
        unorderedEquals(_square.where((corner) => corner != missing)),
      );
    });
  }
}
