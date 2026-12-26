import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/text/note_reading_keys.dart';
import 'package:terminasks/ui/notes/text/note_text_order.dart';

/// What the text of an open note has around it, read or written: its turn when
/// Tab goes through the panel, the focus of the reading and its keys.
class NoteTextFrame extends StatelessWidget {
  /// Creates the frame around the text, which is [child].
  const NoteTextFrame({
    required this.scroll,
    required this.isReading,
    required this.onFocus,
    required this.onEdit,
    required this.child,
    super.key,
  });

  /// Who scrolls the note.
  final ScrollController scroll;

  /// See [NoteReadingKeys.isReading].
  final bool isReading;

  /// See [NoteReadingKeys.onFocus].
  final VoidCallback onFocus;

  /// See [NoteReadingKeys.onEdit].
  final VoidCallback onEdit;

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return NoteTextOrder(
      child: NotesFocusSpot(
        place: openNotePlace,
        builder: (_, focus) => NoteReadingKeys(
          focusNode: focus,
          controller: scroll,
          isReading: isReading,
          onFocus: onFocus,
          onEdit: onEdit,
          child: child,
        ),
      ),
    );
  }
}
