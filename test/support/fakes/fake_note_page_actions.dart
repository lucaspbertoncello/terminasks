import 'package:terminasks/ui/notes/page/note_page_actions.dart';

/// Writes down what the page of a note asks for, in order.
class FakeNotePageActions implements NotePageActions {
  /// One line for each call, such as `move house`.
  final List<String> calls = [];

  @override
  void changeTitle(String title) => calls.add('changeTitle $title');

  @override
  void write() => calls.add('write');

  @override
  void read() => calls.add('read');

  @override
  void move(String? folderId) => calls.add('move $folderId');

  @override
  void ask({required bool isAsking}) => calls.add('ask $isAsking');

  @override
  void delete() => calls.add('delete');
}
