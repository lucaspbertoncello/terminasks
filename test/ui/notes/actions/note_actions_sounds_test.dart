import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/ui/notes/actions/note_actions.dart';
import 'package:terminasks/ui/notes/actions/note_actions_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/database/refused_writes.dart';
import '../../../support/database/sample_rows.dart';
import '../../../support/database/screen_connection.dart';
import '../../../support/oracle/measured_moment.dart';
import '../../../support/sound/recorded_sounds.dart';

typedef _Act = Future<Object?> Function(NoteActions actions);

final List<(String, _Act, AppSound)> _acts = [
  ('created', (a) => a.addNote(), AppSound.create),
  ('taken to another folder', (a) => a.moveNote(_note, folderId: null), _tick),
  ('deleted', (a) => a.deleteNote(_note), AppSound.delete),
];

final List<(String, _Act, AppSound)> _folderActs = [
  ('created', (a) => a.addFolder('casa'), AppSound.create),
  ('renamed', (a) => a.renameFolder(_folder, 'casa'), AppSound.save),
  ('deleted', (a) => a.deleteFolder(_folder), AppSound.delete),
];

const AppSound _tick = AppSound.tick;
const String _note = 'note-1';
const String _folder = 'folder-1';

void main() {
  late RecordedSounds sounds;
  late AppDatabase database;
  late ProviderContainer container;
  NoteActions actions() => container.read(noteActionsProvider);

  setUp(() async {
    sounds = RecordedSounds();
    database = AppDatabase(screenConnection(), now: () => measuredMoment);
    addTearDown(database.close);
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        readNowProvider.overrideWithValue(() => measuredMoment),
        soundPlayerProvider.overrideWithValue(sounds.play),
      ],
    );
    await insertRows(database, {
      'note_folders': noteFolderRow,
      'notes': noteRow,
    });
  });

  for (final (what, table, acts) in [
    ('note', 'notes', _acts),
    ('folder', 'note_folders', _folderActs),
  ]) {
    for (final (name, act, sound) in acts) {
      test('a $what $name is heard once it is saved', () async {
        final turn = Completer<void>();
        unawaited(container.read(writeQueueProvider).run(() => turn.future));

        final asked = act(actions());
        await pumpEventQueue();
        expect(sounds.asked, isEmpty);

        turn.complete();
        await asked;
        expect(sounds.asked, [sound]);
      });

      test('a $what $name is heard only when it is not refused', () async {
        await refuseWrites(database, table);
        await act(actions());
        expect(sounds.asked, isEmpty);

        await acceptWrites(database);
        await act(actions());
        expect(sounds.asked, [sound]);
      });
    }
  }

  test('a folder that keeps its name, for an empty one, is silent', () async {
    expect(await actions().renameFolder(_folder, '  '), isTrue);
    expect(sounds.asked, isEmpty);

    expect(await actions().renameFolder(_folder, 'casa'), isTrue);
    expect(sounds.asked, [AppSound.save]);
  });
}
