import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/ui/notes/page/note_foot.dart';
import 'package:terminasks/ui/notes/page/note_meta.dart';
import 'package:terminasks/ui/notes/page/note_page_actions.dart';

/// The page of the open note, under the head of the panel: its title and what
/// is done with it, its text, and the marks that the text understands.
class NotePage extends StatelessWidget {
  /// Creates the page of [note], as high as its room.
  const NotePage({
    required this.note,
    required this.folders,
    required this.isAsking,
    required this.actions,
    required this.text,
    super.key,
  });

  /// The open note. Its title is only read as the page opens: from then on, the
  /// field has it.
  final Note note;

  /// Every folder, in the order of the screen.
  final List<NoteFolder> folders;

  /// Whether the question about deleting the note is open.
  final bool isAsking;

  /// Hears what the person does.
  final NotePageActions actions;

  /// The text of the note, which fills what is left between the title and the
  /// foot.
  final Widget text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoteMeta(
          note: note,
          folders: folders,
          isAsking: isAsking,
          actions: actions,
        ),
        Expanded(
          child: KeyedSubtree(key: const ValueKey('text'), child: text),
        ),
        const NoteFoot(),
      ],
    );
  }
}
