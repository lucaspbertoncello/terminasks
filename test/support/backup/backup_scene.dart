import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';

import '../fakes/fake_backup_folder.dart';
import '../fakes/recorded_errors.dart';
import '../pump/pump_until_done.dart';
import 'backup_container.dart';
import 'day_copies.dart';

/// How long the app waits to try again a copy that was not made.
const Duration backupPause = Duration(minutes: 15);

/// The app with one task and only the copy of the day before the measured one:
/// the one of today is due.
final class BackupScene {
  BackupScene._(this.folder, this.errors, this.container);

  /// Opens the app. It leaves with the test, or when [container] is disposed.
  static Future<BackupScene> open() async {
    final errors = RecordedErrors();
    final folder = FakeBackupFolder(copies: [copyOfYesterday]);
    final container = await backupContainer(folder, errors: errors);
    return BackupScene._(folder, errors, container);
  }

  /// Where the copies go.
  final FakeBackupFolder folder;

  /// What the app reported.
  final RecordedErrors errors;

  /// The providers of the app.
  final ProviderContainer container;

  /// Asks for the copy of the day, and waits for the end of it.
  Future<void> run(WidgetTester tester) {
    return pumpUntilDone(tester, container.read(backupsProvider.notifier).run);
  }

  /// Lets [time] go by, and what it started end.
  Future<void> pass(WidgetTester tester, Duration time) async {
    await tester.pump(time);
    for (var turn = 0; turn < 10; turn++) {
      await tester.pump(Duration.zero);
    }
  }
}
