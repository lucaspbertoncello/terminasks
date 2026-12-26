import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_list_view.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/page/note_page_view.dart';
import 'package:terminasks/ui/notes/panel/back_to_list.dart';
import 'package:terminasks/ui/notes/panel/notes_head.dart';
import 'package:terminasks/ui/notes/panel/notes_panel_frame.dart';
import 'package:terminasks/ui/notes/panel/open_new_note.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/shown_note.dart';
import 'package:terminasks/ui/shared/motion/entrance.dart';
import 'package:terminasks/ui/shared/motion/sliding_fade.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What the open panel shows: the list, or the open note once the book has it.
/// Each one comes in as it takes the place of the other, under the head.
class NotesPanelView extends ConsumerWidget {
  /// Creates the panel, as high as its room.
  const NotesPanelView({super.key});

  static const String _listTitle = 'notas';
  static const String _noteTitle = 'nota';
  static const String _newNote = '+ nota';
  static const String _newFolder = '+ pasta';

  // From how far a note comes, at the right; the list comes from the left.
  static const double _way = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panel = ref.watch(notesPanelProvider.notifier);
    final state = ref.watch(notesPanelProvider);
    final note = ref.watch(
      lastBookProvider.select((book) => shownNoteOf(state, book)),
    );
    final status = ref.watch(noteWritesProvider.select((it) => it.status));
    final motion = TerminalTheme.of(context).motion;
    return NotesPanelFrame(
      head: NotesHead(
        title: note == null ? _listTitle : _noteTitle,
        status: status,
        onBack: note == null ? null : () => backToList(ref),
        onClose: panel.close,
        actions: [
          if (note == null) ...[
            _HeadButton(
              _newNote,
              key: const ValueKey('newNote'),
              place: newNotePlace,
              onPressed: () => unawaited(openNewNote(context, ref)),
            ),
            _HeadButton(
              _newFolder,
              key: const ValueKey('newFolder'),
              place: (spot: NotesSpot.addFolder, id: null),
              onPressed: () {
                panel.ask(const NamingFolder());
                // With the field already open nothing changes, and the click has
                // taken the focus from it.
                NotesFocus.maybeOf(context)
                    ?.give((spot: NotesSpot.folderName, id: null));
              },
            ),
          ],
        ],
      ),
      child: Entrance(
        // No note has an empty id.
        cue: note ?? '',
        duration: motion.pageIn,
        curve: motion.glide,
        builder: (way, _) => SlidingFade(
          way: way,
          from: Offset(note == null ? -_way : _way, 0),
          child: note == null
              ? const NotesListView()
              : NotePageView(key: ValueKey((note: note)), id: note),
        ),
      ),
    );
  }
}

/// A button at the head of the list.
class _HeadButton extends StatelessWidget {
  const _HeadButton(
    this.label, {
    required this.place,
    required this.onPressed,
    super.key,
  });

  final String label;
  final NotesPlace place;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return NotesFocusSpot(
      place: place,
      builder: (_, focus) => SmallButton(
        label: label,
        kind: SmallButtonKind.head,
        focusNode: focus,
        onPressed: onPressed,
      ),
    );
  }
}
