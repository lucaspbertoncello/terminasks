import 'package:flutter/painting.dart';
import 'package:terminasks/domain/notes/lines/note_line_kind.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// How the text of a note is drawn, the same for reading and for writing.
final class NoteTextStyle {
  /// Takes the look of a note from [_theme].
  NoteTextStyle(this._theme);

  static const double _above = 16;
  static const double _side = 18;

  // From the row on which the letters stand to the line under a link.
  static const double _underLetters = 3;

  // Of the size of the text.
  static const double _arrowSize = 0.9;

  final TerminalThemeData _theme;

  /// The common letters.
  late final TextStyle text = _theme.typography.body.copyWith(
    color: _theme.colors.fg,
  );

  /// The height of each line, whatever letters it has.
  late final StrutStyle strut = StrutStyle.fromTextStyle(
    text,
    forceStrutHeight: true,
  );

  /// The room on each side of the text.
  late final double sideRoom = _theme.metrics.snap(_side);

  /// The room above the text, and below it.
  late final double endRoom = _theme.metrics.snap(_above);

  // Where the line under a link is, from the top of the line of the text.
  late final double _underline =
      _theme.typography.rowOf(_theme.typography.body) + _underLetters;

  // An arrow is smaller than the letters, and takes the room of one of them.
  late final TextStyle _arrow = _arrowOf(text.fontSize ?? kDefaultFontSize);

  /// The line under a link that goes from [left] to [right] in the line number
  /// [row] of the screen, from the corner of the text.
  Rect underlineOf({
    required int row,
    required double left,
    required double right,
  }) {
    final metrics = _theme.metrics;
    final top = metrics.snap(row * TerminalTypography.bodyLine + _underline);
    return Rect.fromLTRB(
      metrics.snap(left),
      top,
      metrics.snap(right),
      top + metrics.hairline,
    );
  }

  /// The letters of [part], in a line that is [kind].
  TextStyle ofPart(NoteLineKind kind, NotePart part) {
    return switch (part.kind) {
      NotePartKind.lineMark => _ofMark(kind),
      NotePartKind.plain => _ofLine(kind),
      NotePartKind.link => _ofLine(kind).copyWith(color: _theme.colors.accent),
      NotePartKind.arrow => _ofLine(kind).merge(_arrow),
      NotePartKind.bracket => _ofLine(kind).copyWith(color: _theme.colors.fg3),
    };
  }

  TextStyle _arrowOf(double size) {
    final small = TextStyle(
      color: _theme.colors.accent,
      fontSize: size * _arrowSize,
    );
    final room = _widthOf('0', text) - _widthOf('↗', text.merge(small));
    return small.copyWith(letterSpacing: room);
  }

  static double _widthOf(String letter, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: letter, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  TextStyle _ofLine(NoteLineKind kind) {
    final colors = _theme.colors;
    return switch (kind) {
      NoteLineKind.text || NoteLineKind.item => text,
      NoteLineKind.topic => text.copyWith(
        color: colors.accent,
        fontWeight: FontWeight.w600,
      ),
      NoteLineKind.box ||
      NoteLineKind.aside => text.copyWith(color: colors.fg3),
      // Drawn by the text, and not by the engine.
      NoteLineKind.done => text.copyWith(
        color: colors.fg3,
        decoration: TextDecoration.lineThrough,
        decorationColor: _theme.tints.struckNote,
      ),
    };
  }

  TextStyle _ofMark(NoteLineKind kind) {
    final colors = _theme.colors;
    return switch (kind) {
      NoteLineKind.topic => text.copyWith(
        color: colors.accent,
        fontWeight: FontWeight.w700,
      ),
      NoteLineKind.done => text.copyWith(
        color: colors.green,
        fontWeight: FontWeight.w600,
      ),
      NoteLineKind.text ||
      NoteLineKind.item ||
      NoteLineKind.box ||
      NoteLineKind.aside => text.copyWith(color: colors.fg3),
    };
  }
}
