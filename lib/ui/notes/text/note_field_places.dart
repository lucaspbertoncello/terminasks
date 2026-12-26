import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:terminasks/domain/notes/links/links_in_note.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/shared/text_areas/letter_measures.dart';
import 'package:terminasks/ui/shared/text_areas/line_stretches.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// A link of the text that is at a point: its number, from 0, and whether it is
/// its arrow that is there.
typedef FoundLink = ({int link, bool isArrow});

/// Where the letters of a note that is being written are.
final class NoteFieldPlaces {
  /// Reads the places in [_field], the text as it was last laid out, in the
  /// look of [_theme].
  const NoteFieldPlaces(this._field, this._theme);

  final RenderEditable _field;
  final TerminalThemeData _theme;

  /// The lines of the screen in which the units from [start] up to [end] are.
  Iterable<LineStretch> stretchesOf(int start, int end) {
    return lineStretches(
      _field.getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: end),
      ),
      line: TerminalTypography.bodyLine,
      width: _field.size.width,
    );
  }

  /// The letters from [start] up to [end], one rectangle for each line, on
  /// whole pixels and from the corner of the text.
  Iterable<Rect> lettersOf(int start, int end) {
    final style = NoteTextStyle(_theme);
    final (:top, :bottom) = letterRows(
      measureLetters(style.text, strut: style.strut),
    );
    final snap = _theme.metrics.snap;
    return stretchesOf(start, end).map((stretch) {
      final (:row, :left, :right) = stretch;
      final line = row * TerminalTypography.bodyLine;
      return Rect.fromLTRB(
        snap(left),
        snap(line + top),
        snap(right),
        snap(line + bottom),
      );
    });
  }

  /// The link of [text] whose letters are at the point [at] of the window, or
  /// null.
  FoundLink? linkAt(Offset at, NoteTextController text) {
    final point = _field.globalToLocal(at);
    // The nearest one: only the links around it are measured.
    final unit = _field.getPositionForPoint(at).offset;
    bool isOn(int start, int end) =>
        lettersOf(start, end).any((letters) => letters.contains(point));
    for (final (index, link) in text.links.indexed) {
      final LinkInNote(:wordStart, :wordEnd, :start, :end) = link;
      if (unit < min(wordStart, start) || unit > max(wordEnd, end)) {
        continue;
      }
      if (isOn(start, end)) {
        return (link: index, isArrow: isPutAway(text.text, link, text.marks));
      }
      if (isOn(wordStart, wordEnd)) {
        return (link: index, isArrow: false);
      }
    }
    return null;
  }
}
