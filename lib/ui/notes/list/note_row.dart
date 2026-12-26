import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_date_text.dart';
import 'package:terminasks/ui/notes/chip/notes_question.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/note_row_content.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/list/notes_row_actions.dart';
import 'package:terminasks/ui/notes/list/notes_row_button.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/notes/middle/notes_middle.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';

/// A note in the list: its name and when it last changed, or what can be done
/// with it.
class NoteRow extends StatelessWidget {
  /// Creates the row of [note].
  const NoteRow({
    required this.note,
    required this.today,
    required this.actions,
    required this.prompt,
    super.key,
  });

  static const String _question = 'excluir a nota?';
  static const String _deleteLabel = 'Excluir a nota';

  /// The note.
  final Note note;

  /// The day it is, which the date is told from.
  final Day today;

  /// What the row asks for.
  final NotesListActions actions;

  /// What waits for a name or an answer in the panel.
  final NotesPrompt? prompt;

  @override
  Widget build(BuildContext context) {
    final isAsking = _isAsking;
    return NotesRowFrame(
      id: note.id,
      isAsking: isAsking,
      builder: (_, {required isLit, required isHovered}) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: NotesFocusSpot(
              place: (spot: NotesSpot.note, id: note.id),
              builder: (_, focus) => NotesRowButton(
                label: note.title,
                focusNode: focus,
                onPressed: () => actions.openNote(note.id),
                child: NoteRowContent(
                  title: note.title,
                  date: isLit
                      ? null
                      : noteDateText(note.changedAt, today: today),
                  isLit: isLit,
                  isHovered: isHovered,
                ),
              ),
            ),
          ),
          if (isAsking)
            NotesMiddle(
              room: NotesRowFrame.height,
              height: SmallButton.height,
              child: NotesQuestion(
                key: const ValueKey('question'),
                id: note.id,
                text: _question,
                onConfirm: () => actions.deleteNote(note.id),
                onKeep: () => actions.ask(null),
              ),
            )
          else if (isLit)
            NotesRowActions(
              children: [
                NotesFocusSpot(
                  place: (spot: NotesSpot.deleteNote, id: note.id),
                  builder: (_, focus) => SmallButton(
                    key: const ValueKey('action:delete'),
                    label: deleteWord,
                    semanticLabel: '$_deleteLabel ${note.title}',
                    kind: SmallButtonKind.delete,
                    focusNode: focus,
                    onPressed: () => actions.ask(AskingAboutNote(note.id)),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  bool get _isAsking => switch (prompt) {
    AskingAboutNote(:final id) => id == note.id,
    _ => false,
  };
}
