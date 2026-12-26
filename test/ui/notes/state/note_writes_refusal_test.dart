import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/notes/note_writes_scene.dart';

const String _failed = 'não salvou; tento de novo na próxima mudança';

void main() {
  for (final (name, refusal) in <(String, Object)>[
    ('refusal', const WriteFailure(isDiskFull: true, cause: 'full')),
    ('mistake', StateError('closed')),
  ]) {
    testWidgets('after a $name the text still waits, and only the head and the '
        'log say so', (tester) async {
      final scene = await NoteWritesScene.of(tester);
      scene.notes
        ..refused.add('gifts')
        ..refusal = refusal;

      scene.writes.change('gifts', body: 'um');
      await scene.wait(700);

      expect(scene.status, NoteSaveStatus.failed);
      expect(scene.announced, ['editando…', _failed]);
      expect(scene.writes.waiting('gifts'), (title: null, body: 'um'));
      expect(scene.container.read(statusMessageProvider), isNull);
      expect(scene.errors.errors, [refusal]);
    });
  }

  testWidgets('the next change saves it all together, and nothing before it', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    scene.notes.refused.add('gifts');
    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);
    scene.notes.refused.clear();
    await scene.wait(5000);
    expect(scene.notes.written, hasLength(1));

    scene.writes.change('gifts', title: 'presentes');
    expect(scene.status, NoteSaveStatus.editing);
    await scene.wait(700);

    expect(scene.notes.written.last, (
      id: 'gifts',
      title: 'presentes',
      body: 'um',
    ));
    expect(scene.status, NoteSaveStatus.saved);
    expect(scene.announced, ['editando…', _failed, 'editando…', 'salvo']);
  });

  testWidgets('a change of another note saves the refused one too', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    scene.notes.refused.add('gifts');
    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);
    scene.notes.refused.clear();

    scene.writes.change('recipes', body: 'dois');
    await scene.wait(700);

    expect((await scene.saved('gifts')).body, 'um');
    expect((await scene.saved('recipes')).body, 'dois');
    expect(scene.status, NoteSaveStatus.saved);
  });

  testWidgets('flush tries again, ends without an error, and a second refusal '
      'is not announced again', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    scene.notes.refused.add('gifts');
    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);

    var hasEnded = false;
    unawaited(scene.writes.flush().then((_) => hasEnded = true));
    await scene.wait(0);
    expect(hasEnded, isTrue);
    expect(scene.notes.written, hasLength(2));
    expect(scene.announced, ['editando…', _failed]);

    scene.notes.refused.clear();
    unawaited(scene.writes.flush());
    await scene.wait(0);
    expect(scene.status, NoteSaveStatus.saved);
    expect((await scene.saved('gifts')).body, 'um');
  });

  for (final (refused, saved) in [('gifts', 'recipes'), ('recipes', 'gifts')]) {
    testWidgets('with $refused refused and $saved saved, the head still says '
        'the failure', (tester) async {
      final scene = await NoteWritesScene.of(tester);
      scene.notes.refused.add(refused);
      scene.writes
        ..change('gifts', body: 'um')
        ..change('recipes', body: 'um');
      await scene.wait(700);

      expect(scene.status, NoteSaveStatus.failed);
      expect(scene.writes.waiting(refused)?.body, 'um');
      expect(scene.writes.waiting(saved), isNull);
      expect((await scene.saved(saved)).body, 'um');
    });
  }

  for (final (name, milliseconds) in [
    ('still to be saved', 0),
    ('already in the queue', 700),
  ]) {
    testWidgets('refused with a newer text $name, it is the newer one that '
        'speaks', (tester) async {
      final scene = await NoteWritesScene.of(tester);
      final gate = scene.notes.holdWrites();
      scene.notes.refusesNext = true;
      scene.writes.change('gifts', body: 'um');
      await scene.wait(700);
      scene.writes.change('gifts', body: 'um e dois');
      await scene.wait(milliseconds);

      gate.complete();
      await scene.wait(0);
      await scene.wait(700);

      expect(scene.errors.errors, hasLength(1));
      expect(scene.announced, ['editando…', 'salvo']);
      expect((await scene.saved('gifts')).body, 'um e dois');
    });
  }

  testWidgets('a note refused while another is being written waits with it', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    final gate = scene.notes.holdWrites();
    scene.notes.refused.add('gifts');
    scene.writes.change('gifts', body: 'um');
    await scene.wait(700);

    scene.writes.change('recipes', body: 'dois');
    gate.complete();
    await scene.wait(0);
    expect(scene.status, NoteSaveStatus.editing);

    await scene.wait(700);
    expect(scene.status, NoteSaveStatus.failed);
    expect((await scene.saved('recipes')).body, 'dois');
  });
}
