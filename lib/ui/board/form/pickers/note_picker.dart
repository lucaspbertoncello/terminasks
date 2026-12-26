import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_choices.dart';
import 'package:terminasks/domain/tasks/chosen_note.dart';
import 'package:terminasks/ui/shared/choice_list/choice_list.dart';

/// The list of the notes that a task may point at: none, each one of the book,
/// and, last, one to be created.
class NotePicker extends StatelessWidget {
  /// Creates the list of the notes of [book], with [note] marked.
  const NotePicker({
    required this.book,
    required this.note,
    required this.maxWidth,
    required this.onChoose,
    required this.onCreate,
    required this.onClose,
    super.key,
  });

  static const String _create = 'criar uma nota com o título da tarefa';

  /// The folders and the notes.
  final NoteBook book;

  /// The note of the form; null when it has none.
  final ChosenNote? note;

  /// The most it is wide, inside the border.
  final double maxWidth;

  /// Hears the id of the note that is chosen, or null for none.
  final ValueChanged<String?> onChoose;

  /// Hears the asking for a new note.
  final VoidCallback onCreate;

  /// Hears Tab, which closes the list.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final counted = noteIn(book, note);
    return ChoiceList(
      choices: [
        (value: null, folder: null, label: noNoteName),
        for (final (:id, :folder, :title) in noteChoices(book))
          (value: id, folder: folder, label: title),
      ],
      chosen: counted?.id,
      create: (
        label: _create,
        isChosen: counted?.isNew ?? false,
        onPressed: onCreate,
      ),
      maxWidth: maxWidth,
      onChoose: onChoose,
      onClose: onClose,
    );
  }
}
