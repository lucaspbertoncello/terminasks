import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/chip/notes_chip.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_list_view.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/panel/notes_head.dart';
import 'package:terminasks/ui/notes/panel/notes_panel_frame.dart';
import 'package:terminasks/ui/notes/panel/open_new_note.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/shown_note.dart';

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
    final state = ref.watch(notesPanelProvider);
    final note = ref.watch(
      lastBookProvider.select((book) => shownNoteOf(state, book)),
    );
    final status = ref.watch(noteWritesProvider.select((it) => it.status));
    // The note itself is still to come: only its head is there.
    if (note != null) {
      return NotesPanelFrame(
        head: NotesHead(
          title: _noteTitle,
          status: status,
          onBack: panel.back,
          onClose: panel.close,
        ),
        child: const SizedBox.shrink(),
      );
    }
    return NotesPanelFrame(
      head: NotesHead(
        title: _listTitle,
        status: status,
        onClose: panel.close,
        actions: [
          NotesFocusSpot(
            place: newNotePlace,
            builder: (_, focus) => NotesChip(
              key: const ValueKey('newNote'),
              label: _newNote,
              kind: NotesChipKind.head,
              focusNode: focus,
              onPressed: () => unawaited(openNewNote(context, ref)),
            ),
          ),
          NotesFocusSpot(
            place: (spot: NotesSpot.addFolder, id: null),
            builder: (_, focus) => NotesChip(
              key: const ValueKey('newFolder'),
              label: _newFolder,
              kind: NotesChipKind.head,
              focusNode: focus,
              onPressed: () {
                panel.ask(const NamingFolder());
                // With the field already open nothing changes, and the click has
                // taken the focus from it.
                NotesFocus.maybeOf(context)
                    ?.give((spot: NotesSpot.folderName, id: null));
              },
            ),
          ),
        ],
      ),
      child: const NotesListView(),
    );
  }
}
