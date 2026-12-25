import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/chip/notes_chip.dart';
import 'package:terminasks/ui/notes/list/notes_list_view.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/panel/notes_head.dart';
import 'package:terminasks/ui/notes/panel/notes_panel_frame.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

/// What the open panel shows: the list, or the open note while it is saved.
class NotesPanelView extends ConsumerWidget {
  /// Creates the panel, as high as its room.
  const NotesPanelView({super.key});

  static const String _listTitle = 'notas';
  static const String _noteTitle = 'nota';
  static const String _newNote = '+ nota';
  static const String _newFolder = '+ pasta';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panel = ref.watch(notesPanelProvider.notifier);
    final noteId = ref.watch(notesPanelProvider.select((it) => it.noteId));
    final isNoteSaved =
        noteId != null &&
        ref.watch(
          savedBookProvider.select((book) => book.value?.find(noteId) != null),
        );
    // The note itself is still to come: only its head is there.
    if (isNoteSaved) {
      return NotesPanelFrame(
        head: NotesHead(
          title: _noteTitle,
          onBack: panel.back,
          onClose: panel.close,
        ),
        child: const SizedBox.shrink(),
      );
    }
    return NotesPanelFrame(
      head: NotesHead(
        title: _listTitle,
        onClose: panel.close,
        actions: [
          NotesChip(
            key: const ValueKey('newNote'),
            label: _newNote,
            kind: NotesChipKind.head,
            // Writing the notes is still to come.
            onPressed: () {},
          ),
          NotesChip(
            key: const ValueKey('newFolder'),
            label: _newFolder,
            kind: NotesChipKind.head,
            onPressed: () => panel.ask(const NamingFolder()),
          ),
        ],
      ),
      child: const NotesListView(),
    );
  }
}
