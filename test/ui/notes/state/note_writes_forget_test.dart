import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';

import '../../../support/notes/note_writes_scene.dart';

void main() {
  testWidgets('forgotten before its time, a note is not written, and nothing '
      'is said', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    scene.writes.change('gifts', body: 'um');
    await scene.wait(690);

    scene.writes.forget('gifts');
    expect(scene.status, NoteSaveStatus.none);
    expect(scene.writes.waiting('gifts'), isNull);
    await scene.wait(700);

    expect(scene.notes.written, isEmpty);
    expect(scene.status, NoteSaveStatus.none);
    expect(scene.announced, ['editando…']);
  });

  testWidgets('with another note waiting, what is said stays, and the other is '
      'saved in its time', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    scene.writes
      ..change('gifts', body: 'um')
      ..change('recipes', body: 'dois')
      ..forget('gifts');
    expect(scene.status, NoteSaveStatus.editing);
    await scene.wait(700);

    expect(scene.notes.written, [(id: 'recipes', title: null, body: 'dois')]);
    expect(scene.status, NoteSaveStatus.saved);
  });

  testWidgets('with another note refused, the failure is still said', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    scene.notes.refused.addAll(['gifts', 'recipes']);
    scene.writes
      ..change('gifts', body: 'um')
      ..change('recipes', body: 'dois');
    await scene.wait(700);

    scene.writes.forget('gifts');
    expect(scene.status, NoteSaveStatus.failed);
    scene.writes.forget('recipes');
    expect(scene.status, NoteSaveStatus.none);
  });

  testWidgets('a save still in the queue writes nothing', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    final turn = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => turn.future));
    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);

    scene.writes.forget('gifts');
    turn.complete();
    await scene.wait(0);

    expect(scene.notes.written, isEmpty);
    expect(scene.status, NoteSaveStatus.none);
  });

  for (final isRefused in [false, true]) {
    testWidgets(
      'a save in the middle that is ${isRefused ? 'refused' : 'done'} '
      'says nothing, and does not wait again',
      (tester) async {
        final scene = await NoteWritesScene.of(tester);
        final gate = scene.notes.holdWrites();
        if (isRefused) {
          scene.notes.refused.add('gifts');
        }
        scene.writes.change('gifts', body: 'um');
        await scene.wait(700);

        scene.writes.forget('gifts');
        gate.complete();
        await scene.wait(0);

        expect(scene.status, NoteSaveStatus.none);
        expect(scene.writes.waiting('gifts'), isNull);
        expect(scene.announced, ['editando…']);
      },
    );
  }

  testWidgets('clearStatus takes away what was said', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);
    expect(scene.status, NoteSaveStatus.saved);

    scene.writes.clearStatus();

    expect(scene.status, NoteSaveStatus.none);
    expect(scene.announced, ['editando…', 'salvo']);
  });

  testWidgets('clearStatus leaves what waits, which is saved in its time', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    scene.writes
      ..change('gifts', body: 'um')
      ..clearStatus();
    expect(scene.status, NoteSaveStatus.none);
    expect(scene.writes.waiting('gifts')?.body, 'um');

    await scene.wait(700);
    expect((await scene.saved('gifts')).body, 'um');
  });

  testWidgets('clearStatus keeps the failure of a text that still waits', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    scene.notes.refused.add('gifts');
    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);

    scene.writes.clearStatus();

    expect(scene.status, NoteSaveStatus.failed);
  });
}
