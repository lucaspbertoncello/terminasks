import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/title/pump_title.dart';

void main() {
  testWidgets('a letter of another font does not push the lines down', (
    tester,
  ) async {
    // Only the font of the tests has it, and its letters stand higher.
    const other = '一';
    final style = blackTitle.copyWith(fontFamilyFallback: ['FlutterTest']);
    await pumpTitle(tester, Text('a$other', style: style), width: 60);
    expect(tester.getSize(find.byType(Text)).height, greaterThan(24));

    await pumpTitle(tester, TitleText('a casa', style: style), width: 50);
    final expected = await _rowsOfLine(tester, 1);
    await pumpTitle(tester, TitleText('a$other casa', style: style), width: 50);

    expect(tester.getSize(_text).height, 48);
    expect(await _rowsOfLine(tester, 1), expected);
  });

  testWidgets('spaces in a row are one, and so is a line break', (
    tester,
  ) async {
    await pumpTitle(
      tester,
      TitleText('pão e leite', style: blackTitle),
      width: 200,
    );
    final expected = await capturePng(tester);

    await pumpTitle(
      tester,
      TitleText('pão  \n e\tleite', style: blackTitle),
      width: 200,
    );

    expect(await capturePng(tester), expected);
  });

  testWidgets('a space that keeps two words together is not one of them', (
    tester,
  ) async {
    const together = 'casa\u00A0bela';
    await pumpTitle(
      tester,
      Text('a\n$together', style: blackTitle),
      width: 100,
    );
    final expected = await capturePng(tester);

    await pumpTitle(
      tester,
      TitleText('a $together', style: blackTitle),
      width: 100,
    );

    expect(await capturePng(tester), expected);
  });

  for (final (name, letter) in [
    ('an emoji', '👩‍🚀'),
    ('a letter and its accent', 'e\u0301'),
  ]) {
    testWidgets('$name, of many codes, is measured as one letter', (
      tester,
    ) async {
      final line = '$letter casa';
      await pumpTitle(tester, Text(line, style: blackTitle), width: 320);
      final box = tester.renderObject<RenderBox>(find.text(line));
      final width = box.getMaxIntrinsicWidth(double.infinity);

      for (final (room, lines) in [
        (width, '$line\npraia'),
        (width - 1, '$letter\ncasa\npraia'),
      ]) {
        await pumpTitle(tester, Text(lines, style: blackTitle), width: room);
        final expected = await capturePng(tester);

        await pumpTitle(
          tester,
          TitleText('$line praia', style: blackTitle),
          width: room,
        );

        expect(await capturePng(tester), expected, reason: '$room px');
      }
    });
  }
}

final Finder _text = find.byType(TitleText);

/// The pixels of the line [index] of the screen, column by column.
Future<List<List<Color>>> _rowsOfLine(WidgetTester tester, int index) async {
  final photo = await capturePixels(tester);
  return [
    for (var x = 0; x < photo.width; x++)
      photo.column(x).sublist(index * 24, (index + 1) * 24),
  ];
}
