import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/look/notes_scene.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/pixels/clean_lines.dart';
import '../support/pixels/rows_of.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/notes_steps.dart';
import '../support/pump/pump_board.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_shell.dart';

const double _pixelRatio = 1.25;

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

  for (final pixelRatio in [1.25, 1.5]) {
    for (final state in ['list', 'note', 'noteFolders']) {
      testWidgets('at ${(pixelRatio * 100).round()}% each line of the notes is '
          'one clean pixel, and only the longest name is cut, in $state', (
        tester,
      ) async {
        await goToNotes(
          tester,
          state,
          window: const Size(980, 640),
          pixelRatio: pixelRatio,
        );

        final pixels = await capturePixels(tester);
        _expectCleanPanel(
          pixels,
          tester.getRect(notesPanel),
          pixelRatio,
          // The one of the head, and those of the title and of the foot.
          lines: state == 'list' ? 1 : 3,
        );
        for (final button
            in state == 'list'
                ? ['newNote', 'newFolder']
                : ['folder', 'delete']) {
          final place = tester.getRect(find.byKey(ValueKey(button)));
          _expectCleanButton(pixels, place, pixelRatio);
        }
        expect(_cutTexts(tester), {if (state == 'list') _longestName});
      }, variant: onWindows);
    }
  }
}

/// Expects the left border of the [panel] of the notes to be clean, and so the
/// [lines] that cross it, the first one right under its head.
void _expectCleanPanel(
  ScreenPixels pixels,
  Rect panel,
  double pixelRatio, {
  required int lines,
}) {
  final colors = clayPalette(Tone.dark);
  expectCleanLeft(
    pixels,
    panel,
    // Lower down, a column of the board may end right beside the panel.
    y: ((panel.top + 8) * pixelRatio).round(),
    pixelRatio: pixelRatio,
    colors: (outside: colors.bg, border: colors.line2, inside: colors.bg1),
  );
  // Left of everything that is written.
  final column = pixels
      .column(((panel.left + 5) * pixelRatio).round())
      .sublist(
        (panel.top * pixelRatio).round(),
        (panel.bottom * pixelRatio).round(),
      );
  expect(column.toSet(), {colors.bg1, colors.line});
  final rows = rowsOf(colors.line, column);
  expect(rows, hasLength(lines));
  expect(rows.first, (48 * pixelRatio).round() - 1);
  for (final row in rows) {
    expect([column[row - 1], column[row + 1]], [colors.bg1, colors.bg1]);
  }
}

/// Expects the four sides of a button of the panel, at [box], to be clean, each
/// at its middle.
void _expectCleanButton(ScreenPixels pixels, Rect box, double pixelRatio) {
  final colors = clayPalette(Tone.dark);
  final border = (
    outside: colors.bg1,
    border: colors.line2,
    inside: colors.bg1,
  );
  expectCleanSides(
    pixels,
    box,
    y: (box.center.dy * pixelRatio).round(),
    pixelRatio: pixelRatio,
    colors: border,
  );
  expectCleanEnds(
    pixels,
    box,
    x: (box.center.dx * pixelRatio).round(),
    pixelRatio: pixelRatio,
    colors: border,
    // At 150% the engine rounds the border at the bottom of `+ nota` one step
    // away, in a pixel that is all of its color.
    slack: 1,
  );
}

/// What is written on the screen and ends in `…`, for lack of room.
Set<String> _cutTexts(WidgetTester tester) => {
  for (final text in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  ))
    if (text.didExceedMaxLines) text.text.toPlainText(),
};

// `recipes` of the notes of the scene.
final String _longestName = notesScene().book.find('recipes')!.title;
