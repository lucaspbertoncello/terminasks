import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/fonts/cursor_reach.dart';
import '../../../support/fonts/field_row.dart';
import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_field.dart';

/// The rows that the cursor paints with it before the first letter of its line,
/// from the top of the field, in physical pixels.
Future<({int first, int last})> _rowsOfCursor(
  WidgetTester tester,
  ShownField field, {
  double pixelRatio = 1,
}) async {
  field.focus.requestFocus();
  await tester.pump();
  final corner = fieldCorner * pixelRatio;
  final column = (await capturePixels(tester)).column(corner.dx.round());
  final accent = clayPalette(Tone.dark).accent;
  final rows = [
    for (final (row, color) in column.indexed)
      if (color == accent) row,
  ];
  final (first, last) = (rows.first, rows.last);
  // All of it is of one color, with sharp ends.
  expect(rows, hasLength(last - first + 1));
  expect([
    column[first - 1],
    column[last + 1],
  ], everyElement(clayPalette(Tone.dark).bg));
  final top = corner.dy.round();
  return (first: first - top, last: last - top);
}

/// The rows of a cursor whose letters stand on [row].
({int first, int last}) _around(int row, AppFont font, {required int size}) {
  final (:above, :below) = cursorReach(font, size: size);
  return (first: row - above, last: row + below - 1);
}

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    for (final (size, row) in [(15, fieldRow(font)), (13, smallFieldRow)]) {
      testWidgets('in ${font.name} of $size px, the cursor of a field of one '
          'line is as high as its letters', (tester) async {
        // It measures the font, which has to be loaded.
        final typography = TerminalTypography(font: font);
        final style = size == 15 ? typography.field : typography.smallField;
        final empty = await pumpField(tester, font: font, style: style);
        expect(
          await _rowsOfCursor(tester, empty),
          _around(row, font, size: size),
        );

        final written = await pumpField(
          tester,
          font: font,
          style: style,
          text: '   casa',
        );
        written.text.selection = const TextSelection.collapsed(offset: 0);
        expect(
          await _rowsOfCursor(tester, written),
          _around(row, font, size: size),
        );
      }, variant: onWindows);
    }

    testWidgets('in ${font.name}, so is the one of a field of many lines, in '
        'each line', (tester) async {
      final typography = TerminalTypography(font: font);
      final field = await pumpField(
        tester,
        font: font,
        style: typography.body,
        text: ' a\n b\n c',
        isMultiline: true,
      );
      final row = typography.rowOf(typography.body).round();

      for (var line = 0; line < 3; line++) {
        field.text.selection = TextSelection.collapsed(offset: 3 * line);
        expect(
          await _rowsOfCursor(tester, field),
          _around(24 * line + row, font, size: 15),
          reason: 'line $line',
        );
      }
    }, variant: onWindows);
  }

  testWidgets('it is the one of today on every system', (tester) async {
    final typography = TerminalTypography(font: AppFont.geist);
    final field = await pumpField(tester, style: typography.field);
    expect(await _rowsOfCursor(tester, field), (first: 3, last: 21));

    final small = await pumpField(tester, style: typography.smallField);
    expect(await _rowsOfCursor(tester, small), (first: 2, last: 18));

    final lines = await pumpField(
      tester,
      style: typography.body,
      isMultiline: true,
    );
    expect(await _rowsOfCursor(tester, lines), (first: 2, last: 20));
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('at 125% it fills whole pixels', (tester) async {
    final field = await pumpField(
      tester,
      style: TerminalTypography(font: AppFont.geist).field,
      pixelRatio: 1.25,
    );

    // From 3.75 to 27.5 of the physical pixels, and the field starts at 12.5.
    final (:first, :last) = await _rowsOfCursor(
      tester,
      field,
      pixelRatio: 1.25,
    );
    expect(last - first + 1, 24);
  }, variant: onWindows);
}
