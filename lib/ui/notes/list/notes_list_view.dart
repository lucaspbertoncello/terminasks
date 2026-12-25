import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/notice/note_notices.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/notes/keys/is_scroll_key.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_list_area.dart';
import 'package:terminasks/ui/notes/list/notes_message.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/list/reveal_focused_row.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/scroll/scroll_keys.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The list of the saved notes. It is empty while they load, and says so when
/// they cannot be read. With the focus in it, the keys scroll it.
class NotesListView extends ConsumerStatefulWidget {
  /// Creates the list, which takes all the room it is given.
  const NotesListView({super.key});

  @override
  ConsumerState<NotesListView> createState() => _NotesListViewState();
}

class _NotesListViewState extends ConsumerState<NotesListView> {
  final ScrollController _scroll = ScrollController();
  late final ScrollKeys _scrollKeys = ScrollKeys(_scroll);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final panel = ref.watch(notesPanelProvider);
    return switch (ref.watch(savedBookProvider)) {
      AsyncData(:final value) => HearKeys(
        onKey: _hear,
        child: RevealFocusedRow(
          child: NotesList(
            book: value,
            foldedFolders: panel.foldedFolders,
            prompt: panel.prompt,
            today: ref.watch(todayProvider),
            actions: _ListActions(ref.watch(notesPanelProvider.notifier)),
            controller: _scroll,
          ),
        ),
      ),
      AsyncError() => const NotesListArea(
        child: NotesMessage([TextSpan(text: notesReadFailureText)]),
      ),
      _ => const NotesListArea(child: SizedBox(width: double.infinity)),
    };
  }

  KeyEventResult _hear(KeyEvent event) {
    final isUsed =
        isScrollKey(event) &&
        _scrollKeys.handle(
          event,
          motion: TerminalTheme.of(context).motion,
          isShift: HardwareKeyboard.instance.isShiftPressed,
        );
    return isUsed ? KeyEventResult.handled : KeyEventResult.ignored;
  }
}

/// What the list asks for: it opens, folds and asks. What writes is still to come,
/// and does nothing.
class _ListActions implements NotesListActions {
  const _ListActions(this._panel);

  final NotesPanelNotifier _panel;

  @override
  void openNote(String id) => _panel.openNote(id);

  @override
  void toggleFolder(String id) => _panel.toggleFolder(id);

  @override
  void ask(NotesPrompt? prompt) => _panel.ask(prompt);

  @override
  void addNote({String? folderId}) {}

  @override
  void saveFolderName(String name) {}

  @override
  void deleteNote(String id) {}

  @override
  void deleteFolder(String id) {}
}
