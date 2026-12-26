import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/fakes/watched_notes_repository.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/platform/ask_to_close.dart';
import '../support/pump/pump_notes.dart';

/// Writes `um livro` in the note `gifts`, open, and lets 100 ms go by.
Future<(ProviderContainer, WatchedNotesRepository)> _write(
  WidgetTester tester,
) async {
  final container = await pumpNotes(
    tester,
    overrides: [watchedNotesRepository()],
  );
  container.read(notesPanelProvider.notifier).openNote('gifts');
  container.read(noteWritesProvider.notifier).change('gifts', body: 'um livro');
  await tester.pump(const Duration(milliseconds: 100));
  final notes = container.read(notesRepositoryProvider);
  return (container, notes as WatchedNotesRepository);
}

void main() {
  testWidgets('what was written 100 ms before closing is saved first', (
    tester,
  ) async {
    await _write(tester);
    final ahead = holdWrites(tester);

    final answers = askToClose(tester);
    await waitForWrite(tester);
    expect(answers, isEmpty);

    ahead.complete();
    await waitForWrite(tester);
    expect(answers, [AppExitResponse.exit]);
    final rows = await savedRows(tester, 'notes');
    final gifts = rows.singleWhere((row) => row['id'] == 'gifts');
    expect(gifts['body'], 'um livro');
  });

  testWidgets('a refused text is tried before closing, and does not hold the '
      'app', (tester) async {
    final (container, notes) = await _write(tester);
    notes.refused.add('gifts');

    final answers = askToClose(tester);
    await waitForWrite(tester);

    expect(notes.written, hasLength(1));
    expect(answers, [AppExitResponse.exit]);
    final writes = container.read(noteWritesProvider.notifier);
    expect(writes.waiting('gifts')?.body, 'um livro');
  });

  testWidgets('with the database stuck, the text and what was ahead of it in '
      'the queue have 2 s for both', (tester) async {
    final (_, notes) = await _write(tester);
    final stuck = notes.holdWrites();
    final ahead = holdWrites(tester);

    final answers = askToClose(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(notes.written, isEmpty);
    ahead.complete();
    await tester.pump(const Duration(milliseconds: 490));
    expect(notes.written, hasLength(1));
    expect(answers, isEmpty);
    await tester.pump(const Duration(milliseconds: 10));
    expect(answers, [AppExitResponse.exit]);

    stuck.complete();
    await waitForWrite(tester);
  });
}
