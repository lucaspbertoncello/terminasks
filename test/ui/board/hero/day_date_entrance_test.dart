import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/hero/date_text.dart';
import 'package:terminasks/ui/board/hero/digit_shapes.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/motion/day_scene.dart';
import '../../../support/motion/seen_through_fades.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/motion/watch_builds.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_date.dart';
import '../../../support/pump/pump_themed.dart';

/// A cell of the number: its column and its row, counted in its digit, and the
/// digit it is in.
typedef _Cell = ({int digit, int column, int row});

final Finder _digits = find.descendant(
  of: find.byKey(const ValueKey('digits')),
  matching: find.byType(CustomPaint),
);
final Finder _text = find.byType(DateText);

Future<void> _show(WidgetTester tester, Day day, {bool isReduced = false}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: measuredDate(day: day),
    ),
    isMotionReduced: isReduced,
  );
}

/// What is drawn of the number: the box of each path, and its color.
List<(Rect, Color)> _drawn(WidgetTester tester) {
  final canvas = TestRecordingCanvas();
  tester
      .widget<CustomPaint>(_digits)
      .painter!
      .paint(canvas, tester.getSize(_digits));
  return [
    for (final RecordedInvocation(:invocation) in canvas.invocations)
      if (invocation.positionalArguments case [
        final Path path,
        final Paint paint,
      ])
        (path.getBounds(), paint.color),
  ];
}

/// The cells of the number of [day], in the order of its digits, from the top.
List<_Cell> _cellsOf(Day day) {
  return [
    for (final (digit, number) in '${day.dayOfMonth}'.split('').indexed)
      for (final (row, codes) in digitRows[int.parse(number)].indexed)
        for (var column = 0; column < codes.length; column++)
          if (codes[column] != '.') (digit: digit, column: column, row: row),
  ];
}

/// Expects each cell of the number of [day] to be as [time] milliseconds after
/// the day opened.
void _expectCells(WidgetTester tester, Day day, int time) {
  const step = digitCell + digitGap;
  final drawn = _drawn(tester);
  final shown = [
    for (final cell in _cellsOf(day))
      if (time > _delayOf(cell)) cell,
  ];
  expect(drawn, hasLength(shown.length), reason: '$time ms');
  for (final (index, cell) in shown.indexed) {
    final way = glide.transform(min(1, (time - _delayOf(cell)) / 240));
    final side = digitCell * (0.2 + 0.8 * way);
    final corner = Offset(cell.digit * 6.0 + cell.column, cell.row * 1.0);
    final (box, color) = drawn[index];
    expect(
      box,
      rectMoreOrLessEquals(
        Rect.fromCenter(
          center: corner * step + const Offset(digitCell / 2, digitCell / 2),
          width: side,
          height: side,
        ),
        epsilon: 0.01,
      ),
      reason: '$cell at $time ms',
    );
    expect(color.a, closeTo(way, 0.001), reason: '$cell at $time ms');
  }
}

/// Expects the number to be a single drawing, in the color of the accent.
void _expectWhole(WidgetTester tester) {
  expect(
    [for (final (_, color) in _drawn(tester)) colorCode(color)],
    [colorCode(clayPalette(Tone.dark).accent)],
  );
}

int _delayOf(_Cell cell) => 15 * (cell.column + cell.row + 4 * cell.digit);

void main() {
  testWidgets('the number that is first shown is whole, and so is its text', (
    tester,
  ) async {
    await _show(tester, today);

    _expectWhole(tester);
    expect(seenThroughFades(tester, _text), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('each cell of the number of a new day grows around its center in '
      '240 ms, 15 ms after the one beside it or above it', (tester) async {
    await _show(tester, today);
    await _show(tester, friday);

    _expectCells(tester, friday, 0);
    var now = 0;
    for (final time in [15, 120, 230, 300, 440]) {
      await tester.pump(Duration(milliseconds: time - now));
      now = time;
      _expectCells(tester, friday, time);
    }
    await tester.pump(const Duration(milliseconds: 10));

    // The last cell is there: they are one drawing again.
    _expectWhole(tester);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the text of a new day comes from 6 px to the left, in 300 ms '
      'after 60', (tester) async {
    await _show(tester, today);
    final rest = tester.getTopLeft(_text);
    void expectSeen(double way) {
      expect(
        tester.getTopLeft(_text),
        offsetMoreOrLessEquals(rest - Offset(6 * (1 - way), 0), epsilon: 0.01),
      );
      expect(seenThroughFades(tester, _text), closeTo(way, 0.001));
    }

    await _show(tester, friday);

    expectSeen(0);
    await tester.pump(const Duration(milliseconds: 60));
    expectSeen(0);
    await tester.pump(const Duration(milliseconds: 150));
    expectSeen(glide.transform(0.5));
    await tester.pump(const Duration(milliseconds: 140));
    expectSeen(glide.transform(290 / 300));
    await tester.pump(const Duration(milliseconds: 10));
    expectSeen(1);
  });

  testWidgets('the same number of another month comes in too', (tester) async {
    await _show(tester, today);

    await _show(tester, Day(2027, 1, 24));

    expect(_drawn(tester), isEmpty);
  });

  testWidgets('the text is not built again on its way', (tester) async {
    await _show(tester, today);
    await _show(tester, friday);
    final built = watchBuilds();

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(built, isNot(contains(DateText)));
  });

  testWidgets('with motion reduced the new day is whole at once', (
    tester,
  ) async {
    await _show(tester, today, isReduced: true);

    await _show(tester, friday, isReduced: true);

    _expectWhole(tester);
    expect(seenThroughFades(tester, _text), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
