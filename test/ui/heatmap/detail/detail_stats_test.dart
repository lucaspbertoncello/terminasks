import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heat_stat.dart';
import 'package:terminasks/ui/heatmap/detail/detail_stats.dart';

import '../../../support/pump/pump_heatmap_detail.dart';
import '../../../support/pump/pump_themed.dart';

// Ten letters: 108 px in the size of a number, 78 in the small one. With the
// 8 px between them, both on one line take 194 px.
const String _letters = '1234567890';

const HeatStat _long = (name: 'longo', value: _letters, note: _letters);
const HeatStat _bare = (name: 'curto', value: '48%', note: null);

Future<void> _pumpStats(
  WidgetTester tester,
  List<HeatStat> stats, {
  required double width,
  double besideGap = 40,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: DetailStats(stats: stats, besideGap: besideGap),
      ),
    ),
  );
}

// The width of the section that gives each of the three numbers [width].
double _sectionFor(double width) => 3 * width + 2 * 24;

bool _isBelow(WidgetTester tester, int index) {
  final value = tester.getRect(detailPart('stat:$index', 'value'));
  final note = tester.getRect(detailPart('stat:$index', 'note'));
  return note.top == value.top + 24;
}

void main() {
  testWidgets('three go on each line, 24 px apart, with 10 between lines', (
    tester,
  ) async {
    await _pumpStats(tester, List.filled(4, _bare), width: _sectionFor(200));

    Rect stat(int index) => tester.getRect(detailPart('stat:$index'));
    expect(stat(0), const Rect.fromLTWH(0, 0, 200, 44));
    expect(stat(1), const Rect.fromLTWH(224, 0, 200, 44));
    expect(stat(2), const Rect.fromLTWH(448, 0, 200, 44));
    expect(stat(3), const Rect.fromLTWH(0, 54, 200, 44));
  });

  testWidgets('the name takes 20 px and the number 24 below it', (
    tester,
  ) async {
    await _pumpStats(tester, const [_bare], width: _sectionFor(200));

    expect(
      tester.getRect(detailPart('stat:0', 'name')),
      const Rect.fromLTWH(0, 0, 200, 20),
    );
    expect(
      tester.getRect(detailPart('stat:0', 'value')),
      const Rect.fromLTWH(0, 20, 200, 24),
    );
  });

  testWidgets('the small text stands 8 px after the number, in a box of 26', (
    tester,
  ) async {
    await _pumpStats(tester, const [_long], width: _sectionFor(200));

    final number = tester.getRect(find.text(_letters).first);
    final note = tester.getRect(detailPart('stat:0', 'note'));
    expect(tester.getSize(detailPart('stat:0', 'value')).height, 26);
    // The left side of its box goes to a whole pixel.
    expect(note.left - number.right, moreOrLessEquals(8, epsilon: 0.5));
    expect(note.height, 24);
  });

  testWidgets('a small text with no room goes below, over the whole width', (
    tester,
  ) async {
    await _pumpStats(tester, const [_long], width: 159);

    final value = tester.getRect(detailPart('stat:0', 'value'));
    expect(value.height, 44);
    expect(
      tester.getRect(detailPart('stat:0', 'note')),
      Rect.fromLTWH(0, value.top + 24, 37, 20),
    );
  });

  // The section next to it starts 40 px after the last number.
  for (final (width, left) in [(47.0, 0.0), (40.0, -6.0)]) {
    testWidgets('below too, it ends 8 px before what is at the right, in '
        '$width px', (tester) async {
      await _pumpStats(tester, const [
        _bare,
        _bare,
        _long,
      ], width: _sectionFor(width));

      final value = tester.getRect(detailPart('stat:2', 'value'));
      expect(
        tester.getRect(detailPart('stat:2', 'note')),
        Rect.fromLTWH(value.left + left, value.top + 24, width, 20),
      );
    });
  }

  testWidgets('all of a line are as high as the highest one', (tester) async {
    await _pumpStats(tester, const [
      _bare,
      _long,
      _bare,
      _bare,
      (name: 'com texto', value: '2', note: 'de 7'),
    ], width: _sectionFor(100));

    double height(int index) =>
        tester.getSize(detailPart('stat:$index')).height;
    expect([height(0), height(1), height(2)], [64, 64, 64]);
    expect([height(3), height(4)], [46, 46]);
  });

  // Each case: where the long one is, among how many, with what after the
  // section, and the two widths of each number at both sides of the limit.
  for (final (name, index, count, beside, stays, goes) in [
    ('before another one, 8 px from it', 0, 3, 40.0, 179.0, 177.0),
    ('last of a line, 8 px from the next section', 2, 3, 40.0, 163.0, 161.0),
    ('last of a narrow window, 8 px after it', 2, 3, 8.0, 195.0, 193.0),
    ('alone on its line, by the next section', 0, 1, 40.0, 39.0, 37.0),
    ('second and last of its line', 1, 2, 40.0, 70.0, 68.0),
  ]) {
    testWidgets('the small text goes down when it would end too close: $name', (
      tester,
    ) async {
      final stats = [
        for (var at = 0; at < count; at++) at == index ? _long : _bare,
      ];

      await _pumpStats(
        tester,
        stats,
        width: _sectionFor(stays),
        besideGap: beside,
      );
      final isBelowWithRoom = _isBelow(tester, index);
      await _pumpStats(
        tester,
        stats,
        width: _sectionFor(goes),
        besideGap: beside,
      );

      expect(isBelowWithRoom, isFalse);
      expect(_isBelow(tester, index), isTrue);
    });
  }
}
