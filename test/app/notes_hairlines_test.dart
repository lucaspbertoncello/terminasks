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
import '../support/pump/pump_notes.dart';

void main() {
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

        final colors = clayPalette(Tone.dark);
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
          expectCleanBorder(
            pixels,
            place,
            pixelRatio: pixelRatio,
            colors: (
              outside: colors.bg1,
              border: colors.line2,
              inside: colors.bg1,
            ),
            // At 150% the engine rounds the border at the bottom of `+ nota` one step
            // away, in a pixel that is all of its color.
            slack: 1,
          );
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

/// What is written on the screen and ends in `…`, for lack of room.
Set<String> _cutTexts(WidgetTester tester) => {
  for (final text in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  ))
    if (text.didExceedMaxLines) text.text.toPlainText(),
};

// `recipes` of the notes of the scene.
final String _longestName = notesScene().book.find('recipes')!.title;
