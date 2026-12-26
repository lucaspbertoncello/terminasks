import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/domain/notes/lines/reading_lines.dart';
import 'package:terminasks/ui/notes/links/link_place.dart';
import 'package:terminasks/ui/notes/text/note_click_area.dart';
import 'package:terminasks/ui/notes/text/note_hint.dart';
import 'package:terminasks/ui/notes/text/note_reading_line.dart';
import 'package:terminasks/ui/notes/text/note_text_style.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The text of a note to be read, with the room around it. It is at least as
/// high as who has it asks, and all of it hears the clicks.
class NoteReading extends StatelessWidget {
  /// Creates the reading of [body].
  const NoteReading({
    required this.body,
    required this.onToggle,
    required this.onOpenLink,
    required this.onLinkMenu,
    required this.onEdit,
    super.key,
  });

  /// The text as it is written.
  final String body;

  /// Turns the box of a line of [body], from 0.
  final ValueChanged<int> onToggle;

  /// Opens a link of [body], by its number from the start, from 0.
  final void Function(int link) onOpenLink;

  /// Asks for the menu of a link of [body].
  final ValueChanged<LinkPlace> onLinkMenu;

  /// Goes to the writing, at the line of [body] that was clicked, from 0; none:
  /// at the end of the note.
  final void Function(int? line) onEdit;

  @override
  Widget build(BuildContext context) {
    final style = NoteTextStyle(TerminalTheme.of(context));
    return NoteClickArea(
      onEdit: onEdit,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: style.endRoom),
        child: body.trim().isEmpty
            ? NoteHint(style: style, onEdit: () => onEdit(null))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _linesIn(style),
              ),
      ),
    );
  }

  List<Widget> _linesIn(NoteTextStyle style) {
    final lines = <Widget>[];
    var units = 0;
    var links = 0;
    for (final (index, line) in readingLines(body).indexed) {
      lines.add(
        NoteReadingLine(
          line,
          index: index,
          firstUnit: units,
          firstLink: links,
          style: style,
          onToggle: onToggle,
          onOpenLink: onOpenLink,
          onLinkMenu: onLinkMenu,
        ),
      );
      for (final part in line.parts) {
        units += part.text.length;
        links += part.kind == NotePartKind.link ? 1 : 0;
      }
    }
    return lines;
  }
}
