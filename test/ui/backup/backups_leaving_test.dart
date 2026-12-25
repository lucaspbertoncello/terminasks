import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';

import '../../support/backup/backup_container.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/pump/pump_until_done.dart';

/// A folder that answers only when the test lets it.
final class _SlowFolder extends FakeBackupFolder {
  _SlowFolder({super.copies});

  /// What reading waits for.
  Completer<void>? reading;

  /// What tidying waits for.
  Completer<void>? tidying;

  /// How many times it was read.
  int reads = 0;

  @override
  Future<List<BackupCopy>> list() async {
    reads++;
    await reading?.future;
    return super.list();
  }

  @override
  Future<void> tidy() async {
    await tidying?.future;
    return super.tidy();
  }
}

/// What a restore does: every provider leaves at once, with what is under way.
void main() {
  for (final (how, failure) in [('', null), (' and fails', noFolder)]) {
    testWidgets('leaving while the folder is read$how stops there', (
      tester,
    ) async {
      final folder = _SlowFolder(copies: [])..reading = Completer();
      final container = await backupContainer(folder);
      final run = container.read(backupsProvider.notifier).run();
      await tester.pump();
      expect(folder.reads, 1);

      container.dispose();
      folder
        ..readFailsWith = failure
        ..reading?.complete();
      await pumpUntilDone(tester, () => run);

      expect(folder.written, isEmpty);
      expect(folder.tidied, 0);
    });

    testWidgets('leaving while the copy is made$how ends with no error', (
      tester,
    ) async {
      final folder = _SlowFolder(copies: []);
      final container = await backupContainer(folder);
      final write = Completer<void>();
      unawaited(container.read(writeQueueProvider).run(() => write.future));
      final run = container.read(backupsProvider.notifier).run();
      await tester.pump();
      expect(folder.reads, 1);

      container.dispose();
      folder.failsWith = failure;
      write.complete();
      await pumpUntilDone(tester, () => run);

      // The copy was already asked for; what comes after it was not.
      expect(folder.tidied, 0);
    });

    testWidgets('leaving while the folder is tidied$how ends with no error', (
      tester,
    ) async {
      final folder = _SlowFolder()..tidying = Completer();
      final container = await backupContainer(folder);
      final run = container.read(backupsProvider.notifier).run();
      await tester.pump();

      container.dispose();
      folder
        ..tidyFailsWith = failure
        ..tidying?.complete();
      await pumpUntilDone(tester, () => run);

      expect(folder.reads, 1);
    });
  }

  testWidgets('a turn that was asked in the middle does not come after '
      'leaving', (tester) async {
    final folder = _SlowFolder()..reading = Completer();
    final container = await backupContainer(folder);
    final backups = container.read(backupsProvider.notifier);
    final run = backups.run();
    unawaited(backups.run());

    container.dispose();
    folder.reading?.complete();
    await pumpUntilDone(tester, () => run);

    expect(folder.reads, 1);
  });

  testWidgets('leaving takes away the wait of the next try', (tester) async {
    final folder = FakeBackupFolder(copies: [])..failsWith = noFolder;
    final container = await backupContainer(folder);
    await pumpUntilDone(tester, container.read(backupsProvider.notifier).run);
    expect(container.read(backupsProvider).problem, BackupProblem.folder);

    // A timer that was left would fail the test.
    container.dispose();
  });
}
