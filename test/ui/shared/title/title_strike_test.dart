import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/title/pump_title.dart';

const Color _red = Color(0xFFFF0000);

/// Where a browser draws the line across a title, by the scale of the screen:
/// how many rows its top is above the foot of the letters, and how many rows it
/// takes.
const List<({double pixelRatio, int above, int rows})> _today = [
  (pixelRatio: 1, above: 6, rows: 1),
  (pixelRatio: 1.25, above: 8, rows: 2),
  (pixelRatio: 1.5, above: 9, rows: 2),
  (pixelRatio: 1.75, above: 11, rows: 2),
  (pixelRatio: 2, above: 12, rows: 3),
];

final TextStyle _struck = blackTitle.copyWith(
  decoration: TextDecoration.lineThrough,
  decorationColor: _red,
);

void main() {
  for (final (:pixelRatio, :above, :rows) in _today) {
    testWidgets('the line across a title fills the rows of today at '
        '$pixelRatio', (tester) async {
      await pumpTitle(
        tester,
        TitleText('H H', style: _struck),
        width: 100,
        pixelRatio: pixelRatio,
      );

      final photo = await capturePixels(tester);
      final top = _footOf(photo, pixelRatio) - above;
      expect(_crossedRows(photo, pixelRatio), [
        for (var row = top; row < top + rows; row++) row,
      ]);
    });
  }

  testWidgets('each line of a title has its own', (tester) async {
    await pumpTitle(tester, TitleText('H H H H', style: _struck), width: 40);

    expect(_crossedRows(await capturePixels(tester), 1), [11, 35]);
  });

  testWidgets('without a color of its own, it takes the one of the letters', (
    tester,
  ) async {
    final style = blackTitle.copyWith(decoration: TextDecoration.lineThrough);
    await pumpTitle(tester, TitleText('H H', style: style), width: 100);

    final photo = await capturePixels(tester);
    expect(photo.at(_gap, 11), blackTitle.color);
  });

  testWidgets('a title that is cut has it only up to the edge', (tester) async {
    await pumpTitle(
      tester,
      TitleText('H' * 30, style: _struck, splitsWords: false),
      width: 100,
    );

    final photo = await capturePixels(tester);
    expect(photo.at(99, 11), _red);
    expect(photo.at(100, 11), titleGround);
  });

  for (final (name, title) in [
    ('after its last line', TitleText('H H H H', style: _struck, maxLines: 1)),
    ('in its only line', TitleText('H H H H', style: _struck, fillsLine: true)),
  ]) {
    testWidgets('a title that goes on $name has it only up to the last letter, '
        'and not across the ellipsis', (tester) async {
      await pumpTitle(tester, title, width: 40);

      // 'H H…': each letter is 9.6 px wide.
      final photo = await capturePixels(tester);
      expect(_strikeRow(photo, from: 1, to: 28), {_red});
      expect(_strikeRow(photo, from: 29, to: 40), {titleGround});
    });
  }

  testWidgets('an ellipsis that is of the title has it too', (tester) async {
    await pumpTitle(tester, TitleText('H H…', style: _struck), width: 40);

    final photo = await capturePixels(tester);
    expect(_strikeRow(photo, from: 1, to: 38), {_red});
  });

  testWidgets('it goes to its new rows with the scale of the screen', (
    tester,
  ) async {
    final title = TitleText('H H', style: _struck);
    await pumpTitle(tester, title, width: 100);
    final box = tester.renderObject(find.byType(TitleText));

    await pumpTitle(tester, title, width: 100, pixelRatio: 2);

    expect(tester.renderObject(find.byType(TitleText)), same(box));
    expect(_crossedRows(await capturePixels(tester), 2), [22, 23, 24]);
  });

  testWidgets('a title that is not done has none', (tester) async {
    for (final style in [
      blackTitle,
      _struck.copyWith(decoration: TextDecoration.none),
    ]) {
      await pumpTitle(tester, TitleText('H H', style: style), width: 100);

      final photo = await capturePixels(tester);
      expect(photo.column(_gap).toSet(), {titleGround});
    }
  });
}

/// A column in the space after the first letter, at the scale of 1.
const int _gap = 14;

/// The colors of the row of the line across the first line of a title, between
/// two columns, at the scale of 1.
Set<Color> _strikeRow(
  ScreenPixels photo, {
  required int from,
  required int to,
}) {
  return {for (var x = from; x < to; x++) photo.at(x, 11)};
}

/// The first row under the ink of the first letter.
int _footOf(ScreenPixels photo, double pixelRatio) {
  return [
    for (var x = 0; x < 9 * pixelRatio; x++)
      photo.column(x).lastIndexWhere((color) => color.r < 0.5) + 1,
  ].reduce(max);
}

/// The rows that the line fills in the space after the first letter. No other
/// row there may have anything.
List<int> _crossedRows(ScreenPixels photo, double pixelRatio) {
  final column = photo.column((_gap * pixelRatio).round());
  expect(column.toSet(), {titleGround, _red});
  return [
    for (final (row, color) in column.indexed)
      if (color == _red) row,
  ];
}
