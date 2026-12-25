import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/notice/note_notices.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/notes/list/notes_list.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_list_area.dart';
import 'package:terminasks/ui/notes/list/notes_message.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

/// The list of the saved notes. It is empty while they load, and says so when
/// they cannot be read.
class NotesListView extends ConsumerStatefulWidget {
  /// Creates the list, which takes all the room it is given.
  const NotesListView({super.key});

  @override
  ConsumerState<NotesListView> createState() => _NotesListViewState();
}

class _NotesListViewState extends ConsumerState<NotesListView> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final panel = ref.watch(notesPanelProvider);
    return switch (ref.watch(savedBookProvider)) {
      AsyncData(:final value) => NotesList(
        book: value,
        foldedFolders: panel.foldedFolders,
        prompt: panel.prompt,
        today: ref.watch(todayProvider),
        actions: _ListActions(ref.watch(notesPanelProvider.notifier)),
        controller: _scroll,
      ),
      AsyncError() => const NotesListArea(
        child: NotesMessage([TextSpan(text: notesReadFailureText)]),
      ),
      _ => const NotesListArea(child: SizedBox(width: double.infinity)),
    };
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
