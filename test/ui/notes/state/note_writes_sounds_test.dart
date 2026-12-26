import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../../support/notes/note_writes_scene.dart';

const AppSound _error = AppSound.error;

void main() {
  testWidgets('what is written and saved is silent, and what the database '
      'refuses is heard', (tester) async {
    final scene = await NoteWritesScene.of(tester);

    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);
    expect(scene.status, NoteSaveStatus.saved);
    expect(scene.sounds.asked, isEmpty);

    scene.notes.refused.add('gifts');
    scene.writes.change('gifts', body: 'dois');
    expect(scene.sounds.asked, isEmpty);
    await scene.wait(700);
    expect(scene.status, NoteSaveStatus.failed);
    expect(scene.sounds.asked, [_error]);
  });

  testWidgets('two notes that are refused together are one error, and another '
      'try that is refused adds none', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    scene.notes.refused.addAll(['gifts', 'moving']);
    scene.writes
      ..change('gifts', body: 'um')
      ..change('moving', body: 'dois');

    await scene.wait(700);
    expect(scene.sounds.asked, [_error]);

    await scene.writes.flush();
    expect(scene.notes.written, hasLength(4));
    expect(scene.sounds.asked, [_error]);
  });

  testWidgets('the next change that is refused is another error', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    scene.notes.refused.add('gifts');

    for (final body in ['um', 'dois']) {
      scene.writes.change('gifts', body: body);
      await scene.wait(700);
    }

    expect(scene.sounds.asked, [_error, _error]);
  });
}
