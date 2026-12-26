import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/focus/place_after.dart';
import 'package:terminasks/ui/notes/keys/notes_panel_keys.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/panel/notes_panel_view.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/shown_note.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The panel of the notes while it is open. It comes from the right as it
/// appears, and leaves at once.
///
/// It takes the focus as it opens, moves it as it changes, and gives it to the
/// selected card as it closes.
class NotesPanel extends ConsumerStatefulWidget {
  /// Creates the panel, which takes no room while it is closed.
  const NotesPanel({super.key});

  @override
  ConsumerState<NotesPanel> createState() => _NotesPanelState();
}

class _NotesPanelState extends ConsumerState<NotesPanel> {
  // From how far to the right it comes.
  static const double _way = 24;

  final GlobalKey<NotesFocusState> _focus = GlobalKey();

  // What the focus has followed up to now.
  late NotesView _seen;

  @override
  void initState() {
    super.initState();
    // Before the screen changes: what leaves it with the focus would hand it to
    // the last card that had it.
    ref
      ..listenManual(notesPanelProvider, (_, _) => _follow())
      ..listenManual(lastBookProvider, (_, _) => _follow());
    _seen = _view;
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = ref.watch(notesPanelProvider.select((it) => it.isOpen));
    final motion = TerminalTheme.of(context).motion;
    return NotesPanelKeys(
      child: NotesFocus(
        key: _focus,
        child: !isOpen
            ? const SizedBox.shrink()
            // The board under it is not drawn again as it comes.
            : RepaintBoundary(
                child: TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: motion.panelIn,
                  curve: motion.glide,
                  builder: (_, shown, panel) => Opacity(
                    opacity: shown,
                    child: Transform.translate(
                      offset: Offset((1 - shown) * _way, 0),
                      child: panel,
                    ),
                  ),
                  child: const NotesPanelView(),
                ),
              ),
      ),
    );
  }

  NotesView get _view => (
    panel: ref.read(notesPanelProvider),
    book: ref.read(lastBookProvider) ?? NoteBook.empty,
  );

  /// Takes the focus to where it is in what the panel shows now. A note that
  /// leaves the book changes the two at once, and is followed once.
  void _follow() {
    final to = _view;
    final from = _seen;
    if (to == from) {
      return;
    }
    _seen = to;
    if (shownNoteOf(to.panel, to.book) != shownNoteOf(from.panel, from.book)) {
      _focus.currentState?.leavePage();
    }
    if (!to.panel.isOpen) {
      if (from.panel.isOpen) {
        _giveBack();
      }
    } else if (!_isToStay(from, to)) {
      final focus = _focus.currentState;
      final place = placeAfter(from, to);
      final isNewNote =
          place == openNotePlace && focus?.awaited.value == noteTitlePlace;
      // A new note is written from its title, which who created it asked for.
      if (place != null && !isNewNote) {
        focus?.give(place);
      }
    }
  }

  /// Whether the focus stays where the person took it, or where the page that
  /// deletes its note has already sent it.
  bool _isToStay(NotesView from, NotesView to) {
    final id = from.panel.noteId;
    final isGone =
        id != null && from.book.find(id) != null && to.book.find(id) == null;
    final focus = _focus.currentState;
    // The name of a folder may be saved once the person is back on the board:
    // closing its field takes nothing from there.
    final isNamed =
        from.panel.prompt is NamingFolder &&
        to.panel.prompt == null &&
        to.panel.noteId == id;
    if (to.panel == from.panel || isGone || isNamed) {
      // Only `×` is there with the list and with the note.
      return !ref.read(notesPanelFocusProvider).hasFocus ||
          (!isNamed && focus?.current?.spot == NotesSpot.close);
    }
    // Back in the list before the note is deleted: it does not count as a row.
    return id != null &&
        to.panel.noteId == null &&
        switch (focus?.awaited.value?.spot) {
          NotesSpot.folder || NotesSpot.note || NotesSpot.addNote => true,
          _ => false,
        };
  }

  void _giveBack() {
    _focus.currentState?.forget();
    releaseFocus(FocusScope.of(context, createDependency: false));
    if (ref.read(selectedCardProvider) case final task?) {
      giveFocus(ref.read(cardFocusProvider(task.id)));
    }
  }
}
