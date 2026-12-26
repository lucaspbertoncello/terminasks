import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_restore.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/restore_backup_provider.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/titles_at_startup.dart';
import '../../support/backup/vault_with.dart';
import '../../support/fakes/fake_backup_bucket.dart';
import '../../support/fakes/recorded_errors.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/tasks/sample_task.dart';

const String _aside = '2026-12-24-143600-antes-de-restaurar.sqlite';
const String _added = 'escrita agora';

/// A restore with the app open, with the real database, the real files and no
/// screen: what the gate does after the frame is done here by hand.
void main() {
  late CopiesPlace place;
  late RecordedErrors errors;
  late FakeBackupBucket bucket;
  late StartupReady app;
  late ProviderContainer container;

  setUp(() async {
    place = CopiesPlace();
    errors = RecordedErrors();
    bucket = FakeBackupBucket();
    await saveData(place.database);
    app = await startWith(place.database) as StartupReady;
    final vault = await vaultWith(exampleKey);
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(app.database),
        backupFolderProvider.overrideWithValue(app.backups),
        readNowProvider.overrideWithValue(() => measuredMoment),
        reportErrorProvider.overrideWithValue(errors.report),
        secretStoreProvider.overrideWithValue(vault),
        backupBucketProvider.overrideWithValue(bucket),
        initialToneProvider.overrideWithValue(Tone.dark),
        initialFontProvider.overrideWithValue(AppFont.geist),
        restoreBackupProvider.overrideWithValue((
          copy, {
          required tone,
          required font,
        }) async {
          container.dispose();
          await StartupRestore(copy).swap(
            app.backups,
            close: app.database.close,
            moment: measuredMoment,
            report: errors.report,
          );
        }),
      ],
    );
  });

  Future<void> restoreCopyOfToday() {
    return container
        .read(backupsProvider.notifier)
        .restore(copyOfToday, isWanted: () => true);
  }

  TasksRepository tasks() {
    return TasksRepository(app.database, now: () => measuredMoment);
  }

  test('a copy that is only in the bucket comes, and takes the place of the '
      'data', () async {
    final file = place.beside('.outro-computador');
    await saveData(file, title: newTitle);
    bucket.answersTo(exampleKey)
      ..copies.add(copyOfToday)
      ..contents[copyOfToday] = file.readAsBytesSync();
    file.deleteSync();
    await container.read(backupsProvider.notifier).look();

    await restoreCopyOfToday();

    expect(errors.all, isEmpty);
    expect(await titlesAtStartup(place.database), {newTitle});
    expect(place.names, unorderedEquals([copyOfToday.fileName, _aside]));
    expect(titlesIn(place.file(_aside)), {oldTitle});
  });

  group('from this computer', () {
    setUp(() async {
      place.copies.createSync();
      await saveData(place.file(copyOfToday.fileName), title: newTitle);
      await container.read(backupsProvider.notifier).look();
    });

    test('a write that the app is making goes to the data that are put '
        'aside', () async {
      final written = container
          .read(writeQueueProvider)
          .run(() => tasks().add(sampleTask().copyWith(title: _added)));

      await restoreCopyOfToday();
      await written;

      expect(errors.all, isEmpty);
      expect(await titlesAtStartup(place.database), {newTitle});
      expect(titlesIn(place.file(_aside)), {oldTitle, _added});
    });

    for (final (what, act) in <(String, Future<void> Function(AppDatabase))>[
      (
        'read that has the database to itself',
        (database) => database.exclusively(
          () => _forEver(database.customSelect('SELECT * FROM tasks').get),
        ),
      ),
      (
        'write',
        (database) => database.transaction(
          () => _forEver(
            () => database.customStatement('UPDATE tasks SET title = ?', [
              _added,
            ]),
          ),
        ),
      ),
    ]) {
      test('a $what that does not end before the database closes is over, '
          'and only who asked for it hears', () async {
        final failures = <Object>[];
        // Out of the queue: nobody waits for it.
        final end = act(app.database).onError((error, _) {
          failures.add(error!);
        });

        await restoreCopyOfToday();

        expect(errors.all, isEmpty);
        expect(await titlesAtStartup(place.database), {newTitle});
        expect(titlesIn(place.file(_aside)), {oldTitle});
        await end;
        expect(failures, hasLength(1));
      });
    }
  });
}

/// Asks the database for something until it refuses.
Future<void> _forEver(Future<void> Function() ask) async {
  while (true) {
    await ask();
  }
}
