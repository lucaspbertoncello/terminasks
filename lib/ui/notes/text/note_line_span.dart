import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/lines/note_line.dart';
import 'package:terminasks/domain/notes/lines/note_line_kind.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';

const String _tab = '\t';

// What is seen of an address that was put away. It takes the place of one unit.
const String _arrow = '↗';

// A tab goes to the next letter that is a multiple of this one.
const int _tabStop = 2;

/// The letters of [line], unit by unit as they are in it, with an arrow in the
/// place of an address put away. The [light] is how much the mouse lights its
/// box, from 0 to 1.
TextSpan noteLineSpan(NoteLine line, NoteTextStyle style, {double light = 0}) {
  final spans = <TextSpan>[];
  var column = 0;
  for (final part in line.parts) {
    final look = style.ofPart(line.kind, part);
    final shown = _isOfBox(line.kind, part.kind)
        ? look.copyWith(color: Color.lerp(look.color, style.text.color, light))
        : look;
    final text = part.kind == NotePartKind.arrow ? _arrow : part.text;
    for (final (index, stretch) in text.split(_tab).indexed) {
      if (index > 0) {
        final width = _tabStop - column % _tabStop;
        spans.add(TextSpan(text: _tab, style: _asWide(shown, width)));
        column += width;
      }
      if (stretch.isNotEmpty) {
        spans.add(TextSpan(text: stretch, style: shown));
        column += stretch.characters.length;
      }
    }
  }
  return TextSpan(style: style.text, children: spans);
}

// Whether the mouse on the box of a line lights the part: all of an open one but
// its links, and only the mark of a done one.
bool _isOfBox(NoteLineKind line, NotePartKind part) {
  return switch (line) {
    NoteLineKind.box => part != NotePartKind.link,
    NoteLineKind.done => part == NotePartKind.lineMark,
    _ => false,
  };
}

// The engine gives a tab the width of one letter of its size. Spacing it would
// push the whole line when the tab is the first of it.
TextStyle _asWide(TextStyle style, int letters) {
  final TextStyle(:fontSize, :letterSpacing) = style;
  return style.copyWith(
    fontSize: fontSize == null ? null : fontSize * letters,
    letterSpacing: letterSpacing == null ? null : letterSpacing * letters,
  );
}
