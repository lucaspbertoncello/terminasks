import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/lines/note_line.dart';
import 'package:terminasks/domain/notes/lines/note_line_kind.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/ui/notes/links/link_place.dart';
import 'package:terminasks/ui/notes/text/note_box_area.dart';
import 'package:terminasks/ui/notes/text/note_line_area.dart';
import 'package:terminasks/ui/notes/text/note_line_span.dart';
import 'package:terminasks/ui/notes/text/note_link_area.dart';
import 'package:terminasks/ui/notes/text/note_link_painter.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/shared/text_areas/text_area.dart';
import 'package:terminasks/ui/shared/text_areas/text_with_areas.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A line of a note that is read, with its box and its links.
class NoteReadingLine extends StatefulWidget {
  /// Creates the line number [index] of the note, from 0.
  const NoteReadingLine(
    this.line, {
    required this.index,
    required this.firstUnit,
    required this.firstLink,
    required this.style,
    required this.onToggle,
    required this.onOpenLink,
    required this.onLinkMenu,
    super.key,
  });

  /// What it says.
  final NoteLine line;

  /// Its number in the note.
  final int index;

  /// How much text comes before it, which is the turn of its links and of its
  /// box when Tab goes through the note.
  final int firstUnit;

  /// How many links come before it.
  final int firstLink;

  /// How it is drawn.
  final NoteTextStyle style;

  /// Turns the box of the line it is given.
  final ValueChanged<int> onToggle;

  /// Opens the link of the note with the number it is given.
  final void Function(int link) onOpenLink;

  /// Asks for the menu of a link of the note.
  final ValueChanged<LinkPlace> onLinkMenu;

  @override
  State<NoteReadingLine> createState() => _NoteReadingLineState();
}

class _NoteReadingLineState extends State<NoteReadingLine> {
  bool _isLit = false;

  @override
  Widget build(BuildContext context) {
    final NoteReadingLine(:line, :style) = widget;
    final motion = TerminalTheme.of(context).motion;
    final areas = _areas;
    return TweenAnimationBuilder(
      tween: Tween<double>(end: _isLit ? 1 : 0),
      duration: motion.option,
      curve: motion.soft,
      // A line keeps its components as its box turns: the focus is in one.
      builder: (_, light, _) => TextWithAreas(
        noteLineSpan(line, style, light: light),
        strut: style.strut,
        sides: style.sideRoom,
        areas: areas,
      ),
    );
  }

  List<TextArea> get _areas {
    final (:kind, :parts) = widget.line;
    final areas = <TextArea>[];
    var at = 0;
    var link = widget.firstLink;
    TextArea? box;
    for (final part in parts) {
      final start = at;
      at += part.text.length;
      if (part.kind == NotePartKind.link) {
        areas.add(_linkArea(part, link++, start: start));
      } else if (part.kind == NotePartKind.lineMark &&
          kind == NoteLineKind.done) {
        box = _boxArea(start, at, isDone: true);
      }
    }
    if (kind == NoteLineKind.box) {
      box = _boxArea(0, at, isDone: false);
    }
    return [
      TextArea(
        start: 0,
        end: at,
        builder: (_, _) => NoteLineArea(widget.index),
      ),
      ?box,
      ...areas,
    ];
  }

  TextArea _boxArea(int start, int end, {required bool isDone}) {
    return TextArea(
      start: start,
      end: end,
      takesLine: isDone,
      builder: (_, pieces) => _inTurn(
        start,
        NoteBoxArea(
          pieces: pieces,
          isDone: isDone,
          onToggle: () => widget.onToggle(widget.index),
          onHover: (isOn) => setState(() => _isLit = isOn),
        ),
      ),
    );
  }

  TextArea _linkArea(NotePart part, int number, {required int start}) {
    final NotePart(text: word, :address) = part;
    return TextArea(
      start: start,
      end: start + word.length,
      reach: NoteLinkPainter.reach,
      builder: (_, pieces) => _inTurn(
        start,
        NoteLinkArea(
          pieces: pieces,
          word: word,
          onOpen: () => widget.onOpenLink(number),
          onMenu: (at) =>
              widget.onLinkMenu((link: number, address: address ?? '', at: at)),
        ),
      ),
    );
  }

  Widget _inTurn(int start, Widget child) {
    return FocusTraversalOrder(
      order: NumericFocusOrder((widget.firstUnit + start).toDouble()),
      child: child,
    );
  }
}
