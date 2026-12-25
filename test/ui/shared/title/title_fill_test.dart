import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/title/pump_title.dart';
import '../../../support/title/title_lines_of.dart';

// In blackTitle, each letter has 9.6 px.
const String _plants = 'Regar as plantas';

void main() {
  test('a line that is filled takes as many letters as fit before the '
      'ellipsis', () {
    expect(titleLinesOf(_plants, width: 120, letter: 10, fillsLine: true), [
      'Regar as pl…',
    ]);
  });

  test('a line that is filled keeps a title that fits', () {
    expect(titleLinesOf(_plants, width: 160, letter: 10, fillsLine: true), [
      _plants,
    ]);
  });

  test('a word wider than a filled line ends in the ellipsis too', () {
    expect(
      titleLinesOf('paralelepipedo', width: 60, letter: 10, fillsLine: true),
      ['paral…'],
    );
  });

  testWidgets('a filled title has one line, and is struck as the others', (
    tester,
  ) async {
    await pumpTitle(
      tester,
      TitleText(
        _plants,
        style: blackTitle.copyWith(decoration: TextDecoration.lineThrough),
        fillsLine: true,
      ),
      width: 116,
    );
    expect(tester.getSize(find.byType(TitleText)), const Size(116, 24));
    final struck = await capturePng(tester);

    await pumpTitle(
      tester,
      Text('Regar as pl…', style: blackTitle, softWrap: false),
      width: 116,
    );

    expect(await capturePng(tester), isNot(struck));
  });

  testWidgets('its letters stand where those of the same Text do', (
    tester,
  ) async {
    await pumpTitle(
      tester,
      Text('Regar as pl…', style: blackTitle, softWrap: false),
      width: 116,
    );
    final expected = await capturePng(tester);

    await pumpTitle(
      tester,
      TitleText(_plants, style: blackTitle, fillsLine: true),
      width: 116,
    );

    expect(await capturePng(tester), expected);
  });
}
