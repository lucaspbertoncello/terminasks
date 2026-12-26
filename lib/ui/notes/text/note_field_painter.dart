import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/shared/text_areas/letter_measures.dart';
import 'package:terminasks/ui/shared/text_areas/line_stretches.dart';
import 'package:terminasks/ui/shared/text_areas/paint_struck.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Which lines a [NoteFieldPainter] draws.
enum NoteFieldLayer {
  /// The one under each link, behind the letters.
  underLetters,

  /// The one across what is done, over the letters.
  overLetters,
}

/// Draws the lines of a note that is being written around its letters, which
/// are of the field. It draws them again with each change of the text; the
/// scroll moves them all together.
class NoteFieldPainter extends CustomPainter {
  /// Creates the drawing of [layer] for the text of [_controller], which is on
  /// the screen in [_field], at [corner] of what is painted.
  NoteFieldPainter(
    this._theme,
    this._controller,
    this._field, {
    required this.layer,
    required this.corner,
  }) : super(repaint: _controller);

  final TerminalThemeData _theme;
  final NoteTextController _controller;
  final GlobalKey<EditableTextState> _field;

  /// What it draws.
  final NoteFieldLayer layer;

  /// Where the text starts.
  final Offset corner;

  @override
  void paint(Canvas canvas, Size size) {
    switch (layer) {
      case NoteFieldLayer.underLetters:
        _underline(canvas);
      case NoteFieldLayer.overLetters:
        final style = NoteTextStyle(_theme);
        paintStruck(
          canvas,
          corner,
          _controller.drawnIn(_theme),
          letters: measureLetters(style.text, strut: style.strut),
          metrics: _theme.metrics,
          stretchesOf: _stretchesOf,
        );
    }
  }

  @override
  bool shouldRepaint(NoteFieldPainter oldDelegate) {
    return _theme != oldDelegate._theme ||
        _controller != oldDelegate._controller ||
        layer != oldDelegate.layer ||
        corner != oldDelegate.corner;
  }

  void _underline(Canvas canvas) {
    final style = NoteTextStyle(_theme);
    final ink = Paint()..color = _theme.tints.linkLine;
    var at = 0;
    for (final line in _controller.lines) {
      for (final NotePart(:text, :kind) in line.parts) {
        final start = at;
        at += text.length;
        if (kind != NotePartKind.link) {
          continue;
        }
        for (final (:row, :left, :right) in _stretchesOf(start, at)) {
          final line = style.underlineOf(row: row, left: left, right: right);
          canvas.drawRect(line.shift(corner), ink);
        }
      }
      // The break of the line.
      at++;
    }
  }

  Iterable<LineStretch> _stretchesOf(int start, int end) {
    final text = _field.currentState?.renderEditable;
    return text == null
        ? const []
        : lineStretches(
            text.getBoxesForSelection(
              TextSelection(baseOffset: start, extentOffset: end),
            ),
            line: TerminalTypography.bodyLine,
            width: text.size.width,
          );
  }
}
