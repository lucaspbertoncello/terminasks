import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/key_hints.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/fonts/load_app_fonts.dart';
import '../../support/oracle/layout_expectations.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_themed.dart';

Finder _hint(int index) => find.byKey(ValueKey('hint:$index'));

Finder _inHint(int index, String part) {
  return find.descendant(
    of: _hint(index),
    matching: find.byKey(ValueKey(part)),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  double width = 1000,
  double pixelRatio = 1,
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, height: 20, child: const KeyHints()),
    ),
    tone: tone,
    font: font,
    pixelRatio: pixelRatio,
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('it tells the ten keys most used, in the order of today', (
    tester,
  ) async {
    await _pump(tester);

    final said = [
      for (final text in tester.widgetList<Text>(find.byType(Text))) text.data,
    ];
    expect(said, [
      ...['[', ']', 'dia'],
      ...['hjkl', 'navegar'],
      ...['shift', '←→', 'mover'],
      ...['x', 'concluir'],
      ...['enter', 'editar'],
      ...['n', 'nova'],
      ...['/', 'buscar'],
      ...['v', 'ver'],
      ...[':', 'comando'],
      ...['?', 'ajuda'],
    ]);
  });

  testWidgets('there are 4 px between the caps of a hint, 7 to its name and '
      '18 to the next one', (tester) async {
    await _pump(tester);

    final first = tester.getRect(_inHint(0, 'key:0'));
    final second = tester.getRect(_inHint(0, 'key:1'));
    final name = tester.getRect(_inHint(0, 'name'));
    expect(first.left, 0);
    expect(second.left - first.right, 4);
    expect(name.left - second.right, 7);
    for (var index = 1; index < 10; index++) {
      final gap =
          tester.getRect(_hint(index)).left -
          tester.getRect(_hint(index - 1)).right;
      expect(gap, moreOrLessEquals(18, epsilon: 1), reason: '$index');
    }
  });

  testWidgets('the fractions of the letters do not add up along the line', (
    tester,
  ) async {
    await _pump(tester);

    // 16 letters in the caps wider than 20 and 54 in the names, of 7,8 each.
    const exact = 16 * 7.8 + 4 * 12 + 7 * 20 + 20 + 54 * 7.8;
    const gaps = 2 * 4 + 10 * 7 + 9 * 18;
    expect(
      tester.getRect(_hint(9)).right,
      moreOrLessEquals(exact + gaps, epsilon: 0.6),
    );
  });

  testWidgets('in Ubuntu Mono the arrows, which come from Geist Mono, have '
      'the room that they take', (tester) async {
    await _pump(tester, font: AppFont.ubuntu);

    final arrows = tester.getRect(_inHint(2, 'key:1'));
    final name = tester.getRect(_inHint(2, 'name'));
    expect(arrows.width, 28);
    expect(name.left - arrows.right, moreOrLessEquals(7, epsilon: 1));
  });

  testWidgets('each hint starts on a whole pixel at 1.25', (tester) async {
    await _pump(tester, pixelRatio: 1.25);

    expectWholePixels([
      for (var index = 0; index < 10; index++) ...[
        tester.getRect(_hint(index)),
        tester.getRect(_inHint(index, 'key:0')),
      ],
    ], 1.25);
  });

  for (final tone in Tone.values) {
    testWidgets('the names are in the faint ink, in ${tone.code}', (
      tester,
    ) async {
      await _pump(tester, tone: tone);

      final style = styleOf(tester, 'navegar');
      expect(style?.color, clayPalette(tone).fg3);
      expect(style?.fontSize, 13);
    });
  }

  testWidgets('in a short room, what does not fit is cut', (tester) async {
    await _pump(tester, width: 100);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(KeyHints)).width, 100);
    expect(
      find.byType(KeyHints),
      paints..clipRect(rect: const Rect.fromLTWH(0, 0, 100, 20)),
    );
  });

  testWidgets('the screen reader does not go through them', (tester) async {
    await _pump(tester);

    expect(
      find.semantics.byLabel(RegExp('navegar|comando|ajuda|hjkl')),
      findsNothing,
    );
  });
}
