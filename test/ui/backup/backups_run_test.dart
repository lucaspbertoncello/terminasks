import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/backup/backup_container.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/day_copies.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/pump/pump_until_done.dart';

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  testWidgets('copies the data when there is no copy of the day', (
    tester,
  ) async {
    final folder = FakeBackupFolder(copies: [copyOfYesterday]);
    final container = await backupContainer(folder);

    await pumpUntilDone(tester, container.read(backupsProvider.notifier).run);

    expect(folder.written, [copyMadeNow]);
    expect(
      container.read(backupsProvider),
      BackupsState(onDisk: [copyMadeNow, copyOfYesterday]),
    );
    expect(container.read(statusMessageProvider), isNull);
  });

  testWidgets('does not copy again on the same day, and tidies the folder', (
    tester,
  ) async {
    final folder = FakeBackupFolder(copies: [copyOfYesterday, copyOfToday]);
    final container = await backupContainer(folder);

    await pumpUntilDone(tester, container.read(backupsProvider.notifier).run);

    expect(folder.written, isEmpty);
    expect(folder.tidied, 1);
    expect(
      container.read(backupsProvider),
      BackupsState(onDisk: [copyOfToday, copyOfYesterday]),
    );
  });

  testWidgets('the one made before a restore is not the one of the day', (
    tester,
  ) async {
    final folder = FakeBackupFolder(
      copies: [copyNamed('2026-12-24-081200-antes-de-restaurar.sqlite')],
    );
    final container = await backupContainer(folder);

    await pumpUntilDone(tester, container.read(backupsProvider.notifier).run);

    expect(folder.written, [copyMadeNow]);
  });

  testWidgets('an old one leaves once the new one is there, and is not '
      'known any more', (tester) async {
    final old = [
      for (var day = 10; day < 24; day++)
        copyNamed('2026-12-$day-081200.sqlite'),
    ];
    final folder = FakeBackupFolder(copies: old);
    final container = await backupContainer(folder);

    await pumpUntilDone(tester, container.read(backupsProvider.notifier).run);

    expect(folder.tidied, 1);
    expect(container.read(backupsProvider).onDisk, [
      copyMadeNow,
      ...old.skip(1).toList().reversed,
    ]);
  });

  testWidgets('data with nothing in it is not copied, and nothing leaves', (
    tester,
  ) async {
    final folder = FakeBackupFolder(copies: [copyOfYesterday]);
    final container = await backupContainer(folder, tasks: []);

    await pumpUntilDone(tester, container.read(backupsProvider.notifier).run);

    expect(folder.written, isEmpty);
    expect(folder.tidied, 0);
    expect(
      container.read(backupsProvider),
      BackupsState(onDisk: [copyOfYesterday]),
    );
  });

  testWidgets('the day is the one of the clock, and not the one on screen', (
    tester,
  ) async {
    final folder = FakeBackupFolder(copies: [copyOfYesterday]);
    final container = await backupContainer(folder);
    container.read(todayProvider.notifier).turnTo(Day(2026, 12, 23));

    await pumpUntilDone(tester, container.read(backupsProvider.notifier).run);

    expect(folder.written, [copyMadeNow]);
  });

  testWidgets('waits for the writes that were asked before', (tester) async {
    final folder = FakeBackupFolder(copies: []);
    final container = await backupContainer(folder);
    final write = Completer<void>();
    unawaited(container.read(writeQueueProvider).run(() => write.future));

    final run = container.read(backupsProvider.notifier).run();
    await tester.pump(const Duration(minutes: 1));
    expect(folder.written, isEmpty);

    write.complete();
    await pumpUntilDone(tester, () => run);
    expect(folder.written, [copyMadeNow]);
  });

  testWidgets('asked in the middle of a turn, it gives one more at the '
      'end', (tester) async {
    final folder = FakeBackupFolder();
    final container = await backupContainer(folder);
    final backups = container.read(backupsProvider.notifier);

    unawaited(backups.run());
    unawaited(backups.run());
    await pumpUntilDone(tester, backups.run);
    expect(folder.tidied, 2);

    await pumpUntilDone(tester, backups.run);
    expect(folder.tidied, 3);
  });
}
