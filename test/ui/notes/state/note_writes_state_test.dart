import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/state/note_writes_state.dart';

// Not constant: two equal constants are the same object.
NoteWritesState _state({
  NoteSaveStatus status = NoteSaveStatus.saved,
  String title = 'mala',
}) {
  return NoteWritesState(status: status, titles: {'n1': title});
}

void main() {
  test('two states with the same in them are equal', () {
    expect(_state(), _state());
    expect(_state().hashCode, _state().hashCode);
  });

  test('a state is not the one that differs in anything', () {
    expect(_state(status: NoteSaveStatus.failed), isNot(_state()));
    expect(_state(title: 'malas'), isNot(_state()));
  });
}
