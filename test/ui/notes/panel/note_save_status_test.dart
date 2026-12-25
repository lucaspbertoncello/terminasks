import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';

void main() {
  test('each status of the saving says what today says', () {
    expect(
      {for (final status in NoteSaveStatus.values) status: status.text},
      {
        NoteSaveStatus.none: '',
        NoteSaveStatus.editing: 'editando…',
        NoteSaveStatus.saved: 'salvo',
        NoteSaveStatus.failed: 'não salvou; tento de novo na próxima mudança',
      },
    );
  });
}
