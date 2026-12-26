import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';

import '../../../support/look/notes_scene.dart';
import '../../../support/notes/note_writes_scene.dart';

/// Opens the note [id], as its page does, and waits for its text.
Future<ProviderSubscription<AsyncValue<String?>>> _open(
  NoteWritesScene scene,
  String id,
) async {
  final text = scene.container.listen(noteTextProvider(id), (_, _) {});
  await scene.wait(0);
  return text;
}

/// Closes the note that is open in [text].
Future<void> _close(
  NoteWritesScene scene,
  ProviderSubscription<AsyncValue<String?>> text,
) async {
  text.close();
  await scene.wait(0);
}

void main() {
  testWidgets(
    'it is the text in the database, and null when the note is gone',
    (tester) async {
      final scene = await NoteWritesScene.of(tester);

      final text = scene.container.listen(noteTextProvider('gifts'), (_, _) {});
      expect(text.read().isLoading, isTrue);
      await scene.wait(0);
      expect(text.read().value, notesScene().bodies['gifts']);

      final gone = await _open(scene, 'gone');
      expect(gone.read(), const AsyncData<String?>(null));
    },
  );

  testWidgets('a text that cannot be read is a failure', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    final database = scene.container.read(appDatabaseProvider);
    await tester.runAsync(
      () => database.customStatement('ALTER TABLE notes RENAME TO lost'),
    );

    final text = await _open(scene, 'gifts');

    expect(text.read().hasError, isTrue);
  });

  for (final written in ['um livro', '']) {
    testWidgets('a refused text comes before the one in the database, also '
        '"$written"', (tester) async {
      final scene = await NoteWritesScene.of(tester);
      scene.notes.refused.add('gifts');
      scene.writes.change('gifts', body: written);
      await scene.wait(700);

      final text = await _open(scene, 'gifts');

      expect(text.read().value, written);
    });
  }

  testWidgets('with only the title waiting, it is the one in the database', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    scene.notes.refused.add('gifts');
    scene.writes.change('gifts', title: 'presentes');
    await scene.wait(700);

    final text = await _open(scene, 'gifts');

    expect(text.read().value, notesScene().bodies['gifts']);
  });

  testWidgets('it is not read again while the note is open, and is when it '
      'opens again, with what was saved', (tester) async {
    final scene = await NoteWritesScene.of(tester);
    final text = await _open(scene, 'gifts');

    scene.writes.change('gifts', body: 'um livro');
    await scene.wait(700);
    expect((await scene.saved('gifts')).body, 'um livro');
    expect(text.read().value, notesScene().bodies['gifts']);
    expect(scene.notes.read, ['gifts']);

    await _close(scene, text);
    final again = await _open(scene, 'gifts');
    expect(again.read().value, 'um livro');
  });

  testWidgets('left and opened again while it is saved, it is the new one', (
    tester,
  ) async {
    final scene = await NoteWritesScene.of(tester);
    final gate = scene.notes.holdWrites();
    final text = await _open(scene, 'gifts');
    scene.writes.change('gifts', body: 'um livro');

    unawaited(scene.writes.flush());
    await _close(scene, text);
    final again = await _open(scene, 'gifts');
    expect(again.read().value, 'um livro');

    gate.complete();
    await scene.wait(0);
    expect(again.read().value, 'um livro');
  });
}
