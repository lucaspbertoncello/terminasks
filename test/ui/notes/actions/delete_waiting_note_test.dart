import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/notes/actions/note_actions_provider.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';

import '../../../support/database/refused_writes.dart';
import '../../../support/notes/note_writes_scene.dart';

/// Deletes the note `gifts`, and puts in the returned list whether it was, and
/// whether something of it still waited when that was told.
List<(bool, bool)> _deleteGifts(NoteWritesScene scene) {
  final answers = <(bool, bool)>[];
  final actions = scene.container.read(noteActionsProvider);
  unawaited(
    actions.deleteNote('gifts').then((isDeleted) {
      answers.add((isDeleted, scene.writes.waiting('gifts') != null));
    }),
  );
  return answers;
}

void main() {
  testWidgets('a deleted note leaves nothing waiting, not even what was '
      'refused', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    scene.notes.refused.add('gifts');
    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);
    expect(scene.status, NoteSaveStatus.failed);

    final answers = _deleteGifts(scene);
    await scene.wait(0);

    expect(answers, [(true, false)]);
    expect(scene.status, NoteSaveStatus.none);
  });

  for (final isSavedFirst in [true, false]) {
    testWidgets('its save, already in the queue '
        '${isSavedFirst ? 'before' : 'after'} the deletion, leaves nothing '
        'said', (tester) async {
      final scene = await NoteWritesScene.of(tester);
      scene.notes.refused.add('gifts');
      final turn = Completer<void>();
      final queue = scene.container.read(writeQueueProvider);
      unawaited(queue.run(() => turn.future));

      scene.writes.change('gifts', body: 'um');
      final List<(bool, bool)> answers;
      if (isSavedFirst) {
        await scene.wait(700);
        answers = _deleteGifts(scene);
      } else {
        answers = _deleteGifts(scene);
        await scene.wait(700);
      }
      turn.complete();
      await scene.wait(0);

      expect(answers, [(true, false)]);
      expect(scene.writes.waiting('gifts'), isNull);
      expect(scene.status, NoteSaveStatus.none);
      // After the deletion, the database is not even asked to write it.
      expect(scene.notes.written, hasLength(isSavedFirst ? 1 : 0));
    });
  }

  testWidgets('a refused deletion leaves what waited, which is saved in its '
      'time', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    final database = scene.container.read(appDatabaseProvider);
    await tester.runAsync(() => refuseWrites(database, 'notes'));
    scene.writes.change('gifts', body: 'um');

    final answers = _deleteGifts(scene);
    await scene.wait(0);
    expect(answers, [(false, true)]);

    await tester.runAsync(() => acceptWrites(database));
    await scene.wait(700);
    expect((await scene.saved('gifts')).body, 'um');
    // The status bar says why it was refused.
    await tester.pump(const Duration(seconds: 7));
  });
}
