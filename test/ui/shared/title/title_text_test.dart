import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/ink_columns.dart';
import '../../../support/title/pump_title.dart';

const String _long = 'Fechar o orçamento da reforma da cozinha';

void main() {
  testWidgets('takes the width it is given and 24 px for each line', (
    tester,
  ) async {
    await pumpTitle(tester, TitleText('casa', style: blackTitle), width: 200);
    expect(tester.getSize(_text), const Size(200, 24));

    await pumpTitle(
      tester,
      TitleText('casa praia', style: blackTitle),
      width: 60,
    );
    expect(tester.getSize(_text), const Size(60, 48));

    await pumpTitle(tester, TitleText('', style: blackTitle), width: 60);
    expect(tester.getSize(_text), const Size(60, 24));
  });

  testWidgets('its letters stand where those of a Text do', (tester) async {
    const lines = 'Devolver os\nlivros da\nbiblioteca';
    await pumpTitle(tester, Text(lines, style: blackTitle), width: 118);
    final expected = await capturePng(tester);

    await pumpTitle(
      tester,
      TitleText('Devolver os livros da biblioteca', style: blackTitle),
      width: 118,
    );

    expect(await capturePng(tester), expected);
  });

  testWidgets('follows the size of text of the system, as a Text does', (
    tester,
  ) async {
    const scaler = TextScaler.linear(1.5);
    await pumpTitle(
      tester,
      Text('casa\npraia', style: blackTitle),
      width: 100,
      scaler: scaler,
    );
    final expected = await capturePng(tester);

    await pumpTitle(
      tester,
      TitleText('casa praia', style: blackTitle),
      width: 100,
    );
    await pumpTitle(
      tester,
      TitleText('casa praia', style: blackTitle),
      width: 100,
      scaler: scaler,
    );

    expect(await capturePng(tester), expected);
  });

  testWidgets('of two ways as good, the scale of the screen takes one', (
    tester,
  ) async {
    const broken = [
      (scale: 1.0, lines: 'mesa que\na conserto\npor com'),
      (scale: 1.25, lines: 'mesa que a\nconserto\npor com'),
    ];
    final expected = <Object>[];
    for (final (:scale, :lines) in broken) {
      final written = Text(lines, style: blackTitle);
      await pumpTitle(tester, written, width: 144, pixelRatio: scale);
      expected.add(await capturePng(tester));
    }

    // The title stays on the screen while its scale changes.
    final title = TitleText('mesa que a conserto por com', style: blackTitle);
    for (final (index, (:scale, lines: _)) in broken.indexed) {
      await pumpTitle(tester, title, width: 144, pixelRatio: scale);
      expect(await capturePng(tester), expected[index], reason: 'at $scale');
    }
  });

  testWidgets('a word that does not fit is cut at the edge', (tester) async {
    final word = TitleText('a' * 30, style: blackTitle, splitsWords: false);
    await pumpTitle(tester, word, width: 100);

    expect(tester.getSize(_text), const Size(100, 24));
    // The letter at the edge is cut in the middle.
    final photo = await capturePixels(tester);
    final line = Offset.zero & Size(titleScreen.width, 24);
    expect(inkColumns(photo, [line], ground: titleGround), [
      (first: 0, last: 99),
    ]);
  });

  testWidgets('with splitsWords, the word goes on in the next line', (
    tester,
  ) async {
    await pumpTitle(tester, TitleText('a' * 15, style: blackTitle), width: 100);

    expect(tester.getSize(_text), const Size(100, 48));
  });

  testWidgets('the line across a done title covers the text and no more', (
    tester,
  ) async {
    await pumpTitle(
      tester,
      TitleText(
        'Correr no parque',
        style: blackTitle.copyWith(decoration: TextDecoration.lineThrough),
      ),
      width: 146,
    );

    final photo = await capturePixels(tester);
    for (final (line, letters) in [(0, 9), (1, 6)]) {
      // At 9,6 px for each letter, with the spaces between the words.
      final end = (letters * 9.6).round();
      final crossed = [
        for (var row = line * 24; row < (line + 1) * 24; row++)
          if ([for (var x = 0; x < end - 1; x++) photo.column(x)[row]]
              .every((color) => color != titleGround))
            row,
      ];
      expect(crossed, isNotEmpty, reason: 'line $line');
      final area = Rect.fromLTWH(0, line * 24, titleScreen.width, 24);
      final ink = inkColumns(photo, [area], ground: titleGround).single;
      expect(ink?.last, lessThanOrEqualTo(end), reason: 'line $line');
    }
  });

  testWidgets('the screen reader does not hear it', (tester) async {
    await pumpTitle(tester, TitleText(_long, style: blackTitle), width: 200);

    expect(find.semantics.byLabel(RegExp('.')), findsNothing);
  });
}

final Finder _text = find.byType(TitleText);
