import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';

import '../../../support/notes/note_writes_scene.dart';

void main() {
  testWidgets('a change says so at once, and is saved 700 ms later', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    expect(scene.status, NoteSaveStatus.none);

    scene.writes.change('gifts', body: 'um livro');
    expect(scene.status, NoteSaveStatus.editing);
    expect(scene.announced, ['editando…']);

    await scene.wait(690);
    expect(scene.notes.written, isEmpty);
    await scene.wait(10);
    expect(scene.status, NoteSaveStatus.saved);
    expect(scene.announced, ['editando…', 'salvo']);
    expect(scene.writes.waiting('gifts'), isNull);
    expect((await scene.saved('gifts')).body, 'um livro');
  });

  testWidgets('three letters in 600 ms are saved once, 700 ms after the last, '
      'with the title and the text of then', (tester) async {
    final scene = await NoteWritesScene.of(tester);

    scene.writes.change('gifts', title: 'p');
    await scene.wait(300);
    scene.writes.change('gifts', body: 'r');
    await scene.wait(300);
    scene.writes.change('gifts', title: 'pr');
    await scene.wait(690);
    expect(scene.notes.written, isEmpty);
    await scene.wait(10);

    expect(scene.notes.written, [(id: 'gifts', title: 'pr', body: 'r')]);
    expect(scene.announced, ['editando…', 'salvo']);
  });

  for (final (name, title, body) in [
    ('the title', 'presentes', null),
    ('the text', null, ''),
  ]) {
    testWidgets('only $name is written when only it changed', (tester) async {
      final scene = await NoteWritesScene.of(tester);

      scene.writes.change('gifts', title: title, body: body);
      expect(scene.writes.waiting('gifts'), (title: title, body: body));
      await scene.wait(700);

      expect(scene.notes.written, [(id: 'gifts', title: title, body: body)]);
    });
  }

  for (final (typed, saved) in [
    ('  lista  de  presentes ', 'lista de presentes'),
    ('', 'sem título'),
  ]) {
    testWidgets('the title "$typed" waits as it was typed, and is saved as '
        '"$saved"', (tester) async {
      final scene = await NoteWritesScene.of(tester);

      scene.writes.change('gifts', title: typed);
      expect(scene.writes.waiting('gifts')?.title, typed);
      await scene.wait(700);

      expect((await scene.saved('gifts')).title, saved);
    });
  }

  testWidgets('a change of nothing is none: it would only move the date', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);

    scene.writes.change('gifts');
    await scene.wait(700);

    expect(scene.status, NoteSaveStatus.none);
    expect(scene.notes.written, isEmpty);
  });

  testWidgets('what changes while it is saved waits, and is saved after, '
      'without what already was', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    final gate = scene.notes.holdWrites();
    scene.writes.change('gifts', title: 'presentes', body: 'um');
    await scene.wait(700);
    expect(scene.notes.written, hasLength(1));

    scene.writes.change('gifts', body: 'um e dois');
    gate.complete();
    await scene.wait(0);
    expect(scene.status, NoteSaveStatus.editing);
    expect(scene.writes.waiting('gifts'), (title: null, body: 'um e dois'));

    await scene.wait(690);
    expect(scene.notes.written, hasLength(1));
    await scene.wait(10);
    expect(scene.notes.written.last, (
      id: 'gifts',
      title: null,
      body: 'um e dois',
    ));
    expect(scene.status, NoteSaveStatus.saved);
    expect(scene.announced, ['editando…', 'salvo']);
  });

  testWidgets('what goes back to what is being saved is saved with it', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    final gate = scene.notes.holdWrites();
    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);

    scene.writes
      ..change('gifts', body: 'uma')
      ..change('gifts', body: 'um');
    gate.complete();
    await scene.wait(0);
    expect(scene.status, NoteSaveStatus.saved);
    expect(scene.writes.waiting('gifts'), isNull);

    await scene.wait(700);
    expect(scene.notes.written, hasLength(1));
  });

  testWidgets('a save waits for its turn in the queue, and takes what was '
      'written until then', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    final turn = Completer<void>();
    final queue = scene.container.read(writeQueueProvider);
    unawaited(queue.run(() => turn.future));

    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);
    expect(scene.notes.written, isEmpty);
    expect(scene.status, NoteSaveStatus.editing);

    scene.writes.change('gifts', body: 'um e dois');
    turn.complete();
    await scene.wait(700);
    expect(scene.notes.written, [
      (id: 'gifts', title: null, body: 'um e dois'),
    ]);
    expect(scene.status, NoteSaveStatus.saved);
  });
}
