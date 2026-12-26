import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';

import '../../../support/notes/note_writes_scene.dart';

void main() {
  testWidgets('flush saves at once, once, and ends when it is saved', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    final gate = scene.notes.holdWrites();
    scene.writes.change('gifts', body: 'um');

    var hasEnded = false;
    unawaited(scene.writes.flush().then((_) => hasEnded = true));
    await scene.wait(0);
    expect(scene.notes.written, hasLength(1));
    expect(hasEnded, isFalse);

    gate.complete();
    await scene.wait(0);
    expect(hasEnded, isTrue);
    expect(scene.status, NoteSaveStatus.saved);
    expect((await scene.saved('gifts')).body, 'um');
    await scene.wait(700);
    expect(scene.notes.written, hasLength(1));
  });

  testWidgets('with nothing waiting, flush ends at once, whatever the queue '
      'does', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    final turn = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => turn.future));

    var hasEnded = false;
    unawaited(scene.writes.flush().then((_) => hasEnded = true));
    await tester.pump();

    expect(hasEnded, isTrue);
    expect(scene.status, NoteSaveStatus.none);
    turn.complete();
  });

  testWidgets(
    'what is being saved is not saved again, and flush waits for it',
    (tester) async {
      final scene = await NoteWritesScene.of(tester);
      final gate = scene.notes.holdWrites();
      scene.writes.change('gifts', body: 'um');
      await scene.wait(700);

      var hasEnded = false;
      unawaited(scene.writes.flush().then((_) => hasEnded = true));
      await scene.wait(0);
      expect(hasEnded, isFalse);

      gate.complete();
      await scene.wait(0);
      expect(hasEnded, isTrue);
      expect(scene.notes.written, hasLength(1));
    },
  );

  testWidgets('two notes that wait are both saved', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    scene.writes
      ..change('gifts', body: 'um')
      ..change('recipes', title: 'ceia');

    unawaited(scene.writes.flush());
    await scene.wait(0);

    expect(scene.notes.written, [
      (id: 'gifts', title: null, body: 'um'),
      (id: 'recipes', title: 'ceia', body: null),
    ]);
    expect(scene.status, NoteSaveStatus.saved);
    expect(scene.announced, ['editando…', 'salvo']);
  });

  testWidgets('gone, it leaves no time running', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    final notes = scene.notes;
    scene.writes.change('gifts', body: 'um');

    scene.container.dispose();
    await scene.wait(700);

    expect(notes.written, isEmpty);
  });

  for (final isRefused in [false, true]) {
    testWidgets('gone while it saves, it says nothing more, '
        '${isRefused ? 'refused' : 'saved'}', (tester) async {
      final scene = await NoteWritesScene.of(tester);
      final notes = scene.notes;
      final gate = notes.holdWrites();
      if (isRefused) {
        notes.refused.add('gifts');
      }
      scene.writes.change('gifts', body: 'um');
      unawaited(scene.writes.flush());
      await scene.wait(0);

      scene.container.dispose();
      gate.complete();
      await scene.wait(0);

      expect(notes.written, hasLength(1));
      expect(scene.errors.errors, isRefused ? [notes.refusal] : isEmpty);
      expect(scene.announced, ['editando…']);
    });
  }
}
