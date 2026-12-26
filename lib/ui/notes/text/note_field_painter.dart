import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/links/links_in_note.dart';
import 'package:terminasks/ui/notes/text/note_field_places.dart';
import 'package:terminasks/ui/notes/text/note_link_lights.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/shared/text_areas/letter_measures.dart';
import 'package:terminasks/ui/shared/text_areas/line_stretches.dart';
import 'package:terminasks/ui/shared/text_areas/paint_struck.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What a [NoteFieldPainter] draws.
enum NoteFieldLayer {
  /// The line under each link and the ground of its arrow, behind the letters.
  underLetters,

  /// The line across what is done, over the letters.
  overLetters,
}

/// Draws what a note that is being written has around its letters, which are of
/// the field: the lines, and the ground of the arrow under the mouse. It draws
/// them again with each change of the text or of the lights; the scroll moves
/// them all together.
class NoteFieldPainter extends CustomPainter {
  /// Creates the drawing of [layer] for the text of [_controller], which is on
  /// the screen in [_field], at [corner] of what is painted, with its links as
  /// lit as [_lights] say.
  NoteFieldPainter(
    this._theme,
    this._controller,
    this._field,
    this._lights, {
    required this.layer,
    required this.corner,
  }) : super(repaint: Listenable.merge([_controller, _lights]));

  final TerminalThemeData _theme;
  final NoteTextController _controller;
  final GlobalKey<EditableTextState> _field;
  final NoteLinkLights _lights;

  /// What it draws.
  final NoteFieldLayer layer;

  /// Where the text starts.
  final Offset corner;

  @override
  void paint(Canvas canvas, Size size) {
    final text = _field.currentState?.renderEditable;
    if (text == null) {
      return;
    }
    final places = NoteFieldPlaces(text, _theme);
    switch (layer) {
      case NoteFieldLayer.underLetters:
        _drawLinks(canvas, places);
      case NoteFieldLayer.overLetters:
        final style = NoteTextStyle(_theme);
        paintStruck(
          canvas,
          corner,
          _controller.drawnIn(_theme),
          letters: measureLetters(style.text, strut: style.strut),
          metrics: _theme.metrics,
          stretchesOf: places.stretchesOf,
        );
    }
  }

  @override
  bool shouldRepaint(NoteFieldPainter oldDelegate) {
    return _theme != oldDelegate._theme ||
        _controller != oldDelegate._controller ||
        _lights != oldDelegate._lights ||
        layer != oldDelegate.layer ||
        corner != oldDelegate.corner;
  }

  void _drawLinks(Canvas canvas, NoteFieldPlaces places) {
    for (final (index, link) in _controller.links.indexed) {
      final light = _lights.of(index);
      _underline(
        canvas,
        places.stretchesOf(link.wordStart, link.wordEnd),
        light: light,
      );
      if (light > 0 && isPutAway(_controller.text, link, _controller.marks)) {
        _lightArrow(
          canvas,
          places.lettersOf(link.start, link.end),
          light: light,
        );
      }
    }
  }

  void _underline(
    Canvas canvas,
    Iterable<LineStretch> word, {
    required double light,
  }) {
    final TerminalThemeData(:tints, :colors) = _theme;
    final style = NoteTextStyle(_theme);
    final ink = Paint()
      ..color =
          Color.lerp(tints.linkLine, colors.accent, light) ?? colors.accent;
    for (final (:row, :left, :right) in word) {
      final line = style.underlineOf(row: row, left: left, right: right);
      canvas.drawRect(line.shift(corner), ink);
    }
  }

  void _lightArrow(
    Canvas canvas,
    Iterable<Rect> arrow, {
    required double light,
  }) {
    final ground = Paint()
      ..color = fadeColor(_theme.tints.linkArrowGround, light);
    for (final place in arrow) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          place.shift(corner),
          const Radius.circular(TerminalCorners.block),
        ),
        ground,
      );
    }
  }
}
