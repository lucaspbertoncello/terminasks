import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/ui/notes/chip/notes_question.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/middle/notes_middle.dart';
import 'package:terminasks/ui/notes/page/note_folder_menu.dart';
import 'package:terminasks/ui/notes/page/note_page_actions.dart';
import 'package:terminasks/ui/notes/page/note_title_field.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The line at the top of an open note: its title, the button of its folder,
/// and the one that deletes it, or the question that takes its place.
class NoteMeta extends StatelessWidget {
  /// Creates the line of [note].
  const NoteMeta({
    required this.note,
    required this.folders,
    required this.isAsking,
    required this.actions,
    super.key,
  });

  static const double _above = 12;
  static const double _below = 10;
  static const double _side = 16;
  static const double _gap = 8;

  /// The open note.
  final Note note;

  /// Every folder, in the order of the screen.
  final List<NoteFolder> folders;

  /// Whether the question about deleting the note is open.
  final bool isAsking;

  /// Hears what the person does.
  final NotePageActions actions;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        metrics.snap(_side),
        metrics.snap(_above),
        metrics.snap(_side),
        metrics.snap(_below),
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.line, width: metrics.hairline),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _TitleAndFolder(
              note: note,
              folders: folders,
              isAsking: isAsking,
              actions: actions,
            ),
          ),
          SizedBox(width: metrics.snap(_gap)),
          NotesMiddle(
            room: NoteTitleField.height,
            height: SmallButton.height,
            child: KeyedSubtree(
              key: const ValueKey('ask'),
              child: isAsking ? _Question(actions) : _DeleteButton(actions),
            ),
          ),
        ],
      ),
    );
  }
}

/// The title, and the folder at its right. A folder with a long name is cut
/// before the title has too little room.
class _TitleAndFolder extends StatelessWidget {
  const _TitleAndFolder({
    required this.note,
    required this.folders,
    required this.isAsking,
    required this.actions,
  });

  // The least width of the title, and the one it has beside the question.
  static const double _leastTitle = 120;
  static const double _leastTitleAsking = 80;

  final Note note;
  final List<NoteFolder> folders;
  final bool isAsking;
  final NotePageActions actions;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final gap = metrics.snap(NoteMeta._gap);
    final least = metrics.snap(isAsking ? _leastTitleAsking : _leastTitle);
    return LayoutBuilder(
      builder: (_, room) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: NoteTitleField(
              title: note.title,
              onChanged: actions.changeTitle,
              onWrite: actions.write,
              onRead: actions.read,
            ),
          ),
          SizedBox(width: gap),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: max(0, room.maxWidth - least - gap),
            ),
            child: NotesMiddle(
              room: NoteTitleField.height,
              height: SmallButton.height,
              child: NoteFolderMenu(
                folders: folders,
                folderId: note.folderId,
                onMove: actions.move,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton(this.actions);

  final NotePageActions actions;

  @override
  Widget build(BuildContext context) {
    return NotesFocusSpot(
      place: (spot: NotesSpot.deleteOpenNote, id: null),
      builder: (_, focus) => SmallButton(
        key: const ValueKey('delete'),
        label: deleteWord,
        kind: SmallButtonKind.delete,
        focusNode: focus,
        onPressed: () => actions.ask(isAsking: true),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.actions);

  static const String _question = '$deleteWord?';

  final NotePageActions actions;

  @override
  Widget build(BuildContext context) {
    return NotesQuestion(
      key: const ValueKey('question'),
      id: null,
      text: _question,
      onConfirm: actions.delete,
      onKeep: () => actions.ask(isAsking: false),
    );
  }
}
