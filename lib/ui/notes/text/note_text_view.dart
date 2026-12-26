import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/lines/toggle_box.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/text/note_reading.dart';
import 'package:terminasks/ui/notes/text/note_reading_keys.dart';
import 'package:terminasks/ui/notes/text/note_text_order.dart';
import 'package:terminasks/ui/notes/text/note_unread.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';

/// The text of an open note. It is read from the database once, and from then on
/// the text is here: what changes it is saved in a while.
///
/// Nothing is written while the text has not come, nor when it could not be
/// read.
class NoteTextView extends ConsumerStatefulWidget {
  /// Creates the text of the note [noteId], as large as its room. Another note
  /// needs another key.
  const NoteTextView({required this.noteId, super.key});

  /// The open note.
  final String noteId;

  @override
  ConsumerState<NoteTextView> createState() => NoteTextViewState();
}

/// The text of an open note, for who takes the focus to it.
class NoteTextViewState extends ConsumerState<NoteTextView> {
  // The reading comes before everything in it.
  static const double _first = -1;

  final ScrollController _scroll = ScrollController();

  // The text since the first change made here.
  String? _changed;

  /// Goes to the reading, with the focus.
  void read() => NotesFocus.maybeOf(context)?.give(openNotePlace);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = ref.watch(noteTextProvider(widget.noteId));
    final body = _changed ?? text.value;
    return NoteTextOrder(
      child: FocusTraversalOrder(
        order: const NumericFocusOrder(_first),
        child: NotesFocusSpot(
          place: openNotePlace,
          builder: (_, focus) => NoteReadingKeys(
            focusNode: focus,
            controller: _scroll,
            onEdit: () => _edit(null),
            child: switch (body) {
              final body? => _area(body),
              null when text.hasError => const NoteUnread(),
              null => const SizedBox.expand(),
            },
          ),
        ),
      ),
    );
  }

  Widget _area(String body) {
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (_, room) => TerminalScrollArea(
          controller: _scroll,
          keepsBarRoom: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: room.maxHeight),
            child: NoteReading(
              body: body,
              onToggle: _toggle,
              onOpenLink: _openLink,
              onEdit: _edit,
            ),
          ),
        ),
      ),
    );
  }

  void _toggle(int line) {
    // A click may come before the frame in which a deleted note leaves.
    final isInBook =
        mounted && ref.read(lastBookProvider)?.find(widget.noteId) != null;
    if (!isInBook) {
      return;
    }
    final body = _changed ?? ref.read(noteTextProvider(widget.noteId)).value;
    final turned = body == null ? null : toggleBox(body, line);
    if (turned == null) {
      return;
    }
    setState(() => _changed = turned);
    ref.read(noteWritesProvider.notifier).change(widget.noteId, body: turned);
  }

  // The menu of a link is still to come.
  void _openLink(int link) {}

  // The field where the note is written is still to come.
  void _edit(int? line) {}
}
