import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../support/cursor/drawn_cursor.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/pixels/clean_lines.dart';
import '../support/pixels/compare_colors.dart';
import '../support/pixels/rows_of.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_board.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_shell.dart';

const double _pixelRatio = 1.25;

// Of the 255 of each channel: the ring is a color over another one.
const int _ringSlack = 2;

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    testWidgets('at 125% each line is one clean pixel, in ${tone.code}', (
      tester,
    ) async {
      await pumpShell(tester, tone: tone, pixelRatio: _pixelRatio);

      final pixels = await capturePixels(tester);

      expect((pixels.width, pixels.height), (1920, 1080));
      final column = pixels.column(5);
      expect(column.toSet(), {colors.bg1, colors.line, colors.bg});
      expect(rowsOf(colors.line, column), [50, 1037]);
      expect(column[49], colors.bg1);
      expect(column[51], colors.bg);
      expect(column[1036], colors.bg);
      expect(column[1038], colors.bg1);
    });

    testWidgets('at 125% the borders of the columns and of the cards are one '
        'clean pixel, in ${tone.code}', (tester) async {
      await pumpBoard(tester, 'board', tone: tone, pixelRatio: _pixelRatio);

      final pixels = await capturePixels(tester);

      for (final (column, card) in [
        ('late', 'books'),
        ('todo', 'essay'),
        ('doing', 'letter'),
        ('done', 'run'),
      ]) {
        final cardBox = tester.getRect(cardPart(card));
        final y = (cardBox.center.dy * _pixelRatio).round();
        expectCleanSides(
          pixels,
          tester.getRect(find.byKey(ValueKey('column:$column'))),
          y: y,
          pixelRatio: _pixelRatio,
          colors: (outside: colors.bg, border: colors.line2, inside: colors.bg),
        );
        expectCleanSides(
          pixels,
          cardBox,
          y: y,
          pixelRatio: _pixelRatio,
          colors: (outside: colors.bg, border: colors.line, inside: colors.bg2),
        );
      }
    }, variant: onWindows);

    testWidgets('at 125% the border of the form is one clean pixel, in '
        '${tone.code}', (tester) async {
      await withShadows(
        () => pumpBoard(tester, 'formNew', tone: tone, pixelRatio: _pixelRatio),
      );

      expectCleanBorder(
        await capturePixels(tester),
        tester.getRect(formBox),
        pixelRatio: _pixelRatio,
        colors: (
          outside: isNot(anyOf(colors.line2, colors.bg1)),
          border: colors.line2,
          inside: colors.bg1,
        ),
      );
    }, variant: onWindows);

    testWidgets('at 125% the border of the cursor is one clean pixel, in '
        '${tone.code}', (tester) async {
      await pumpBoard(tester, 'cursor', tone: tone, pixelRatio: _pixelRatio);

      final ring = Color.alphaBlend(
        TerminalTints(colors, tone).cursorRing,
        colors.bg,
      );
      expectCleanBorder(
        await capturePixels(tester),
        drawnCursor(tester)!.border,
        pixelRatio: _pixelRatio,
        colors: (
          outside: predicate<Color>(
            (found) => isCloseColor(found, ring, _ringSlack),
            'is close to ${colorCode(ring)}',
          ),
          border: colors.accent,
          inside: colors.bg,
        ),
      );
    }, variant: onWindows);

    testWidgets('at 125% the mode block has clean edges, in ${tone.code}', (
      tester,
    ) async {
      await pumpShell(tester, tone: tone, pixelRatio: _pixelRatio);

      final column = (await capturePixels(tester)).column(24);

      // Under the line of the status bar: the mark of the app is above it, in
      // the same color.
      final bar = column.sublist(1038);
      expect(bar.toSet(), {colors.bg1, colors.accent});
      final block = rowsOf(colors.accent, bar);
      expect(block, hasLength(25));
      expect(block.last - block.first, 24);
    });
  }
}
