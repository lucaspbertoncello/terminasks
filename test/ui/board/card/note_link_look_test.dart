import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/sample_task.dart';

final Finder _link = find.byKey(const ValueKey('note'));

Widget _card({bool isNarrow = false}) {
  final task = sampleTask().copyWith(noteId: () => 'n1');
  return testCard(task, isNarrow: isNarrow);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the link is 26 px high, at the bottom right of the text', (
    tester,
  ) async {
    await pumpCards(tester, [_card()]);

    final link = tester.getRect(_link);
    final card = tester.getRect(cardPart('t1'));
    final title = tester.getRect(cardPart('t1', 'title'));
    final move = tester.getRect(cardPart('t1', 'move'));
    expect(link.height, 26);
    expect(link.right, moreOrLessEquals(move.right, epsilon: 0.5));
    expect(card.right - link.right, moreOrLessEquals(15, epsilon: 0.5));
    expect(link.bottom, title.top + 26);
    // The two share the column of the wider one, which is the button.
    expect(title.right, moreOrLessEquals(move.left - 10, epsilon: 1));
  });

  for (final (name, isNarrow, side) in [
    ('wide', false, 13.0),
    ('narrow', true, 10.0),
  ]) {
    testWidgets('a $name card leaves $side px on each side of the words of the '
        'link', (tester) async {
      await pumpCards(tester, [_card(isNarrow: isNarrow)]);

      final link = tester.getRect(_link);
      final words = tester.getRect(find.text('nota ↗'));
      expect(words.left - link.left, side);
      expect(link.right - words.right, side);
    });
  }

  for (final tone in Tone.values) {
    for (final isHovered in [false, true]) {
      testWidgets(
        'the underline of the link is painted 3 px below the letters, '
        '${isHovered ? 'whole under the mouse' : 'at 55%'}, in ${tone.code}',
        (tester) async {
          await pumpCards(tester, [_card()], tone: tone);
          final link = tester.getRect(_link);
          if (isHovered) {
            final mouse = await addMouse(tester);
            await mouse.moveTo(link.center);
          }
          await tester.pumpAndSettle();
          final theme = TerminalTheme.of(tester.element(_link));
          final photo = await capturePixels(tester);
          final accent = clayPalette(tone).accent;

          // One row, under the word and the arrow, and under nothing else.
          final row = link.top.round() + 20;
          final ground = photo.at(link.left.round() + 3, row);
          final line = isHovered
              ? accent
              : Color.alphaBlend(theme.tints.linkLine, ground);
          for (var x = link.left.round() + 15; x < link.right - 15; x++) {
            expect(
              isCloseColor(photo.at(x, row), line, 2),
              isTrue,
              reason: '$x',
            );
          }
          final under = photo.at(link.center.dx.round(), row + 1);
          expect(isCloseColor(under, ground, 2), isTrue);
        },
      );
    }
  }
}
