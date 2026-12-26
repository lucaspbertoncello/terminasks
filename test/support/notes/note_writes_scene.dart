import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../database/fill_notes.dart';
import '../database/sample_rows.dart';
import '../database/screen_connection.dart';
import '../fakes/recorded_errors.dart';
import '../fakes/watched_notes_repository.dart';
import '../look/notes_scene.dart';
import '../pump/pump_day.dart';
import '../sound/recorded_sounds.dart';

/// The saving of the notes without a screen, over a database in memory that has
/// those of [notesScene]. The clock is the one of the test.
final class NoteWritesScene {
  NoteWritesScene._(
    this._tester,
    this.container,
    this.announced,
    this.errors,
    this.sounds,
  );

  /// Creates the scene.
  static Future<NoteWritesScene> of(WidgetTester tester) async {
    final notes = notesScene();
    final database = AppDatabase(screenConnection(), now: () => notes.now);
    addTearDown(database.close);
    await tester.runAsync(
      () => fillNotes(database, notes.book, bodies: notes.bodies),
    );
    final announced = <String>[];
    final errors = RecordedErrors();
    final sounds = RecordedSounds();
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        readNowProvider.overrideWithValue(() => notes.now),
        announceProvider.overrideWithValue(announced.add),
        reportErrorProvider.overrideWithValue(errors.report),
        soundPlayerProvider.overrideWithValue(sounds.play),
        watchedNotesRepository(),
      ],
    );
    return NoteWritesScene._(tester, container, announced, errors, sounds);
  }

  final WidgetTester _tester;

  /// The providers of the scene.
  final ProviderContainer container;

  /// What the screen reader was told, in order.
  final List<String> announced;

  /// What was told to the log.
  final RecordedErrors errors;

  /// The sounds that were asked for.
  final RecordedSounds sounds;

  /// Who saves the notes.
  NoteWritesNotifier get writes => container.read(noteWritesProvider.notifier);

  /// What the head of the panel says.
  NoteSaveStatus get status => container.read(noteWritesProvider).status;

  /// The notes, which wait or refuse when they are told to.
  WatchedNotesRepository get notes =>
      container.read(notesRepositoryProvider) as WatchedNotesRepository;

  /// Lets [milliseconds] go by, and then the database answer.
  Future<void> wait(int milliseconds) async {
    await _tester.pump(Duration(milliseconds: milliseconds));
    await waitForDatabase(_tester);
  }

  /// The title and the text of the note [id] in the database.
  Future<({Object? title, Object? body})> saved(String id) async {
    final database = container.read(appDatabaseProvider);
    final row = await _tester.runAsync(() => rowOf(database, 'notes', id));
    return (title: row?['title'], body: row?['body']);
  }
}
