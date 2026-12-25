import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

import '../../support/backup/sample_failures.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/pump/pump_gate.dart';
import '../../support/tasks/sample_task.dart';

/// A folder that writes down in which part of the frame it was read.
final class _WatchedFolder extends FakeBackupFolder {
  final List<SchedulerPhase> reads = [];

  @override
  Future<List<BackupCopy>> list() {
    reads.add(SchedulerBinding.instance.schedulerPhase);
    return super.list();
  }
}

void main() {
  testWidgets('the copy is asked for once, after the first frame', (
    tester,
  ) async {
    final folder = _WatchedFolder();

    await pumpGate(tester, first: readyStartup(backups: folder));
    expect(folder.reads.first, SchedulerPhase.postFrameCallbacks);

    await tester.pumpAndSettle();
    expect(folder.tidied, 1);
  });

  testWidgets('it is asked for again when the day turns', (tester) async {
    final folder = FakeBackupFolder();
    await pumpGate(tester, first: readyStartup(backups: folder));
    await tester.pumpAndSettle();

    tester.container().read(todayProvider.notifier).turnTo(Day(2026, 12, 25));
    await tester.pumpAndSettle();

    expect(folder.tidied, 2);
  });

  testWidgets('data that did not open is not copied, until it opens', (
    tester,
  ) async {
    final unread = _WatchedFolder();
    final folder = _WatchedFolder();
    await pumpGate(
      tester,
      first: StartupFailed(backups: unread, reason: 'outro motivo'),
      load: () async => readyStartup(backups: folder),
    );
    await tester.pumpAndSettle();
    expect(unread.reads, isEmpty);
    expect(tester.container().read(backupFolderProvider), same(unread));

    await tester.tap(find.text('tentar de novo'));
    await tester.pumpAndSettle();

    expect(unread.reads, isEmpty);
    expect(folder.tidied, 1);
    expect(tester.container().read(backupFolderProvider), same(folder));
  });

  testWidgets('a copy that fails is told on the bar', (tester) async {
    final database = WatchedDatabase();
    await TasksRepository(
      database,
      now: () => measuredMoment,
    ).add(sampleTask());
    final folder = FakeBackupFolder(copies: [])..failsWith = diskFull;

    await pumpGate(
      tester,
      first: readyStartup(database: database, backups: folder),
    );
    await tester.pumpAndSettle();

    expect(find.text(diskFullText), findsOneWidget);
    // It would be tried again in 15 minutes: that leaves with the app.
    await tester.pumpWidget(const SizedBox());
  });
}
