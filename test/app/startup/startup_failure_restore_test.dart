import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/startup/startup_failure_screen.dart';

import '../../support/backup/day_copies.dart';
import '../../support/backup/restore_texts.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_backups_panel.dart';
import '../../support/pump/pump_failure_copies.dart';
import '../../support/pump/pump_gate.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/sound/recorded_sounds.dart';

/// A copy restored from the screen of the data that did not open, with no
/// database open.
void main() {
  late FakeBackupFolder folder;
  late RecordedSounds sounds;

  setUp(() {
    folder = FakeBackupFolder(copies: [copyOfToday, copyOfYesterday]);
    sounds = RecordedSounds();
  });

  StartupFailed failed() {
    return StartupFailed(backups: folder, reason: brokenDataText);
  }

  /// Shows the screen, which then loads [loaded], and restores the copy of
  /// yesterday from its panel.
  Future<void> restoreYesterday(
    WidgetTester tester, {
    StartupResult Function()? loaded,
  }) async {
    await pumpGate(
      tester,
      first: failed(),
      load: loaded == null ? null : () async => loaded(),
      playSound: sounds.play,
    );
    await openFailureCopies(tester);
    await swapCopy(tester, 1);
    await settleLayer(tester);
  }

  testWidgets('the app opens with the copy, says which one came, and makes no '
      'sound', (tester) async {
    await restoreYesterday(tester, loaded: () => readyStartup(backups: folder));

    expect(find.byType(AppShell), findsOne);
    expect(find.byType(StartupFailureScreen), findsNothing);
    expect(backupsBox, findsNothing);
    expect(find.text(yesterdayRestoredText), findsOne);
    expect(await folder.list(), hasLength(3));
    expect(sounds.asked, isEmpty);
    await tester.pump(const Duration(seconds: 6));
  }, variant: onWindows);

  testWidgets('a broken copy says so in its line, and all stays as it was', (
    tester,
  ) async {
    folder.prepareFailures.add(const RestoreFailure(RestoreProblem.damaged));

    // It would fail if the data were loaded again.
    await restoreYesterday(tester);

    expect(
      writtenIn(tester, backupsPart('copy:1')),
      contains('esta cópia está estragada'),
    );
    expect(find.text(brokenDataText), findsOne);
    expect(await folder.list(), hasLength(2));
    expect(sounds.asked, isEmpty);
    // Nothing is heard on this screen: only the screen reader is told.
    expect(tester.takeAnnouncements().map((said) => said.message), [
      'esta cópia está estragada',
    ]);
  }, variant: onWindows);

  testWidgets('a swap that fails comes back to the screen, which says why and '
      'still leads to the copies', (tester) async {
    folder.swapFailsWith = const RestoreFailure(RestoreProblem.inUse);

    await restoreYesterday(tester, loaded: failed);

    expect(find.text(notSwappedBecause(inUseText)), findsOne);
    expect(backupsBox, findsNothing);
    expect(sounds.asked, isEmpty);

    tester.view.physicalSize = smallestWindow;
    await tester.pump();
    expect(failureRestore.hitTestable(), findsOne);
    await openFailureCopies(tester);
    expect(backupsPart('copy:1'), findsOne);
  }, variant: onWindows);

  testWidgets('a copy that came and does not open leaves the way to the data '
      'of before', (tester) async {
    await restoreYesterday(tester, loaded: failed);

    expect(find.text(brokenDataText), findsOne);
    await openFailureCopies(tester);
    expect(
      writtenIn(tester, backupsPart('copy:0')),
      contains('antes de restaurar'),
    );
  }, variant: onWindows);
}
