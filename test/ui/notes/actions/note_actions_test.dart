import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/notes/notes_repository.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/notes/actions/note_actions.dart';
import 'package:terminasks/ui/notes/actions/note_actions_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/database/refused_writes.dart';
import '../../../support/database/sample_rows.dart';
import '../../../support/database/screen_connection.dart';
import '../../../support/oracle/measured_moment.dart';

const String _refusal = 'o banco recusou a gravação; a mudança foi desfeita';

/// The actions over a new database in memory, with `new` as the next id.
({ProviderContainer container, AppDatabase database, NoteActions actions})
_scene() {
  final database = AppDatabase(screenConnection(), now: () => measuredMoment);
  addTearDown(database.close);
  final container = ProviderContainer.test(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      readNowProvider.overrideWithValue(() => measuredMoment),
      newIdProvider.overrideWithValue(() => 'new'),
    ],
  );
  return (
    container: container,
    database: database,
    actions: container.read(noteActionsProvider),
  );
}

/// The names of the folders that are saved.
Future<List<Object?>> _folderNames(AppDatabase database) async {
  final rows = await rowsOf(database, 'note_folders');
  return [for (final row in rows) row['name']];
}

/// Notes whose reading breaks before anything is written.
final class _UnreadableNotes extends Fake implements NotesRepository {
  @override
  Future<void> move(String id, {required String? folderId}) async {
    throw const FormatException('unreadable');
  }
}

void main() {
  test('addNote saves a note without a name and gives its id', () async {
    final (container: _, :database, :actions) = _scene();

    expect(await actions.addNote(folderId: 'gone'), 'new');

    final note = await rowOf(database, 'notes', 'new');
    expect(note['title'], 'sem título');
    expect(note['folder_id'], isNull);
  });

  test('the name of a folder is cleaned before it is saved', () async {
    final (container: _, :database, :actions) = _scene();

    expect(await actions.addFolder('  to \n  buy '), 'new');
    expect(await _folderNames(database), ['to buy']);

    expect(await actions.renameFolder('new', '  to   sell '), isTrue);
    expect(await _folderNames(database), ['to sell']);
  });

  test('an empty name keeps the old one', () async {
    final (container: _, :database, :actions) = _scene();
    await actions.addFolder('recipes');

    expect(await actions.renameFolder('new', '   '), isTrue);

    expect(await _folderNames(database), ['recipes']);
  });

  test('a write waits for its turn in the queue', () async {
    final (:container, :database, :actions) = _scene();
    final turn = Completer<void>();
    final queue = container.read(writeQueueProvider);
    unawaited(queue.run(() => turn.future));

    final added = actions.addNote();
    await pumpEventQueue();
    expect(await rowsOf(database, 'notes'), isEmpty);

    turn.complete();
    expect(await added, 'new');
    expect(await rowsOf(database, 'notes'), hasLength(1));
  });

  test('moveNote takes a note to a folder, or to the root, and leaves its date '
      'as it was', () async {
    final (container: _, :database, :actions) = _scene();
    await insertRows(database, {
      'note_folders': noteFolderRow,
      'notes': noteRow,
    });
    final before = await rowOf(database, 'notes', 'note-1');

    expect(await actions.moveNote('note-1', folderId: null), isTrue);
    expect(await rowOf(database, 'notes', 'note-1'), {
      ...before,
      'folder_id': null,
    });

    expect(await actions.moveNote('note-1', folderId: 'folder-1'), isTrue);
    expect(await rowOf(database, 'notes', 'note-1'), {
      ...before,
      'folder_id': 'folder-1',
    });
  });

  for (final (name, table, refused, ask) in [
    ('addNote', 'notes', null, (NoteActions a) => a.addNote()),
    ('addFolder', 'note_folders', null, (NoteActions a) => a.addFolder('x')),
    (
      'renameFolder',
      'note_folders',
      false,
      (NoteActions a) => a.renameFolder('folder-1', 'x'),
    ),
    (
      'moveNote',
      'notes',
      false,
      (NoteActions a) => a.moveNote('note-1', folderId: null),
    ),
    ('deleteNote', 'notes', false, (NoteActions a) => a.deleteNote('note-1')),
    (
      'deleteFolder',
      'note_folders',
      false,
      (NoteActions a) => a.deleteFolder('folder-1'),
    ),
  ]) {
    test('a refused $name gives $refused and says why', () async {
      final (:container, :database, :actions) = _scene();
      await insertRows(database, {
        'note_folders': noteFolderRow,
        'notes': noteRow,
      });
      await refuseWrites(database, table);
      container.listen(statusMessageProvider, (_, _) {});

      expect(await ask(actions), refused);

      expect(container.read(statusMessageProvider)?.text, _refusal);
    });
  }

  test('a reading that fails before the write is told too', () async {
    final container = ProviderContainer.test(
      overrides: [
        notesRepositoryProvider.overrideWithValue(_UnreadableNotes()),
      ],
    );
    container.listen(statusMessageProvider, (_, _) {});
    final actions = container.read(noteActionsProvider);

    expect(await actions.moveNote('note-1', folderId: null), isFalse);

    expect(container.read(statusMessageProvider)?.text, _refusal);
  });
}
