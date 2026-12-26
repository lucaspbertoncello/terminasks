import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';

/// Writes down what the list of notes asks for, in order.
class FakeNotesListActions implements NotesListActions {
  /// One line for each call, such as `openNote moving`.
  final List<String> calls = [];

  @override
  void openNote(String id) => calls.add('openNote $id');

  @override
  void toggleFolder(String id) => calls.add('toggleFolder $id');

  @override
  void addNote({String? folderId}) => calls.add('addNote $folderId');

  @override
  void saveFolderName(String name) => calls.add('saveFolderName $name');

  @override
  void deleteNote(String id) => calls.add('deleteNote $id');

  @override
  void deleteFolder(String id) => calls.add('deleteFolder $id');

  @override
  void ask(NotesPrompt? prompt) {
    calls.add(switch (prompt) {
      null => 'ask nothing',
      NamingFolder(:final id) => 'ask name of $id',
      AskingAboutNote(:final id) => 'ask about note $id',
      AskingAboutFolder(:final id) => 'ask about folder $id',
      AskingAboutOpenNote() => 'ask about the open note',
    });
  }
}
