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
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';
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

  @override
  void initState() {
    super.initState();
    // Before the screen changes: what leaves it with the focus would hand it to
    // the last card that had it.
    ref
      ..listenManual(notesPanelProvider, _followPanel)
      ..listenManual<NoteBook?>(
        savedBookProvider.select((book) => book.value),
        _followBook,
      );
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

  void _followPanel(NotesPanelState? from, NotesPanelState to) {
    if (from == null) {
      return;
    }
    // The name of a folder may be saved once the person is back on the board:
    // closing its field takes nothing from there.
    final isNamed =
        from.prompt is NamingFolder &&
        to.prompt == null &&
        to.noteId == from.noteId;
    if (to.isOpen && isNamed && !ref.read(notesPanelFocusProvider).hasFocus) {
      return;
    }
    if (to.isOpen) {
      final book = ref.read(savedBookProvider).value ?? NoteBook.empty;
      _give(placeAfter(from, to, book: book));
    } else if (from.isOpen) {
      _giveBack();
    }
  }

  /// The open note may be saved, or go, while it is open. A person who is on the
  /// board stays there.
  void _followBook(NoteBook? from, NoteBook? to) {
    if (ref.read(notesPanelFocusProvider).hasFocus) {
      _give(
        placeAfterBook(
          from ?? NoteBook.empty,
          to ?? NoteBook.empty,
          panel: ref.read(notesPanelProvider),
        ),
      );
    }
  }

  void _give(NotesPlace? place) {
    if (place != null) {
      _focus.currentState?.give(place);
    }
  }

  void _giveBack() {
    _focus.currentState?.forget();
    releaseFocus(FocusScope.of(context, createDependency: false));
    if (ref.read(selectedCardProvider) case final task?) {
      giveFocus(ref.read(cardFocusProvider(task.id)));
    }
  }
}
