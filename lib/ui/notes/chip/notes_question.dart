import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/shared/small_button/small_question.dart';

/// The word of the buttons that delete.
const String deleteWord = 'excluir';

/// A question and its two answers, 'excluir' and 'manter'.
///
/// In a room that is too narrow for one line, the question goes on in the next
/// ones, and the answers stay beside its first line.
class NotesQuestion extends StatelessWidget {
  /// Asks [text] about the folder or the note [id]; without it, about the open
  /// note.
  const NotesQuestion({
    required this.id,
    required this.text,
    required this.onConfirm,
    required this.onKeep,
    super.key,
  });

  static const String _keep = 'manter';

  /// The folder or the note of the list it is about; null for the open note.
  final String? id;

  /// What is asked.
  final String text;

  /// What 'excluir' does.
  final VoidCallback onConfirm;

  /// What 'manter' does.
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    return NotesFocusSpot(
      place: (spot: NotesSpot.keep, id: id),
      builder: (_, focus) => SmallQuestion(
        text: text,
        confirmLabel: deleteWord,
        keepLabel: _keep,
        keepFocus: focus,
        onConfirm: onConfirm,
        onKeep: onKeep,
      ),
    );
  }
}
