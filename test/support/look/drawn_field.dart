import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/domain/notes/lines/writing_lines.dart';
import 'package:terminasks/ui/shared/text_areas/line_stretches.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../input/write_in_note.dart';
import 'drawn_reading.dart';
import 'look_lines.dart';
import 'note_drawing.dart';
import 'shown_lines.dart';
import 'written_text.dart';

// How far the letters of a browser are from the two ends of a line.
const double _aroundLetters = 2.5;

/// The note that is written on the screen. Its areas are the words of the links
/// and the cells of the arrows, without any room around them.
NoteDrawing drawnField(WidgetTester tester) {
  final field = tester.state<EditableTextState>(noteField).renderEditable;
  final written = field.text!.toPlainText().split('\n');
  final lines = <LookLine>[];
  final letters = _lettersOf(tester, field);
  final byLine = <List<NoteLetter>>[];
  var start = 0;
  for (final (index, text) in written.indexed) {
    lines.addAll(
      noteLinesOf(
        index,
        brokenLines(
          text,
          (from, to) => _placesOf(field, start + from, start + to),
          empty: field.localToGlobal(
            Offset(0, lines.length * TerminalTypography.bodyLine),
          ),
        ),
      ),
    );
    byLine.add(letters.sublist(start, start + text.length));
    // The break of the line.
    start += text.length + 1;
  }
  return (lines: lines, letters: byLine, areas: _areasOf(tester, field));
}

/// The ink is the one of the screen. The lines across what is done are drawn
/// apart, from the text of the note.
List<NoteLetter> _lettersOf(WidgetTester tester, RenderEditable field) {
  final theme = TerminalTheme.of(tester.element(noteField));
  final drawn = noteFieldText(tester).drawnIn(theme);
  final struck = [
    for (final run in runsIn(drawn, field))
      for (final _ in run.text.split('')) isStruck(run.style),
  ];
  return [
    for (final run in runsIn(field.text!, field))
      for (final (index, letter) in run.text.split('').indexed)
        (
          text: letter,
          ink: run.style.color,
          weight: (run.style.fontWeight ?? FontWeight.normal).value,
          isStruck: struck[run.start + index],
        ),
  ];
}

List<LookArea> _areasOf(WidgetTester tester, RenderEditable field) {
  final areas = <LookArea>[];
  var at = 0;
  final note = noteFieldText(tester);
  for (final line in writingLines(note.text, note.marks)) {
    for (final NotePart(:kind, :text) in line.parts) {
      final start = at;
      at += text.length;
      final (name, shown) = switch (kind) {
        NotePartKind.link => ('link', text),
        NotePartKind.arrow => ('arrow', '↗'),
        _ => (null, text),
      };
      if (name != null) {
        final place = _placesOf(
          field,
          start,
          at,
        ).reduce((one, other) => one.expandToInclude(other));
        areas.add((
          kind: name,
          text: shown,
          rect: Rect.fromLTRB(
            place.left,
            place.top + _aroundLetters,
            place.right,
            place.bottom - _aroundLetters,
          ),
        ));
      }
    }
    // The break of the line.
    at++;
  }
  return [
    ...areas.where((area) => area.kind == 'link'),
    ...areas.where((area) => area.kind == 'arrow'),
  ];
}

/// Where the units of the text from [start] up to [end] are in the window, as
/// high as the lines.
List<Rect> _placesOf(RenderEditable field, int start, int end) {
  const height = TerminalTypography.bodyLine;
  final corner = field.localToGlobal(Offset.zero);
  return [
    for (final (:row, :left, :right) in lineStretches(
      field.getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: end),
      ),
      line: height,
      width: field.size.width,
    ))
      Rect.fromLTRB(
        left,
        row * height,
        right,
        (row + 1) * height,
      ).shift(corner),
  ];
}
