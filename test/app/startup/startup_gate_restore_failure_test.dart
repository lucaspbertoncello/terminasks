import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/startup/startup_failure_screen.dart';

import '../../support/backup/day_copies.dart';
import '../../support/backup/restore_texts.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/fakes/recorded_errors.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_gate.dart';
import '../../support/pump/pump_restore.dart';

const RestoreFailure _held = RestoreFailure(
  RestoreProblem.inUse,
  cause: 'held',
);
final String _notSwapped = notSwappedBecause(inUseText);
final Finder _retry = find.text('tentar de novo');

StartupFailed _failed({bool hasEndedSwap = false}) {
  return StartupFailed(
    backups: FakeBackupFolder(),
    reason: brokenDataText,
    hasEndedSwap: hasEndedSwap,
  );
}

void main() {
  late FakeBackupFolder folder;
  late RecordedErrors errors;
  late List<AppSound> played;

  setUp(() {
    folder = FakeBackupFolder();
    errors = RecordedErrors();
    played = [];
  });

  /// Restores a copy in an app that then loads each of [results], in order.
  Future<void> restoreThenLoad(
    WidgetTester tester,
    List<StartupResult> results, {
    StartupResult? first,
  }) async {
    await pumpGate(
      tester,
      first: first ?? readyStartup(backups: folder),
      load: () async => results.removeAt(0),
      errors: errors,
      playSound: played.add,
    );
    await waitForDatabase(tester);
    await pumpRestored(tester, copyOfYesterday);
  }

  Future<void> tryAgain(WidgetTester tester) async {
    await tester.tap(_retry);
    await waitForDatabase(tester);
  }

  testWidgets('a swap that fails opens with the data of before, and the bar '
      'says why for 7 s', (tester) async {
    folder.swapFailsWith = _held;

    await restoreThenLoad(tester, [readyStartup()]);

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.text(_notSwapped), findsOneWidget);
    expect(errors.errors, [_held]);
    expect(played, [AppSound.error]);
    await tester.pump(const Duration(milliseconds: 6999));
    expect(find.text(_notSwapped), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_notSwapped), findsNothing);
  });

  testWidgets('when the data do not open after it either, the screen says '
      'why it was not swapped', (tester) async {
    folder.swapFailsWith = _held;

    await restoreThenLoad(tester, [_failed()]);

    expect(find.byType(StartupFailureScreen), findsOneWidget);
    expect(find.text(_notSwapped), findsOneWidget);
    expect(find.text(brokenDataText), findsNothing);
    expect(find.text('here/terminasks.sqlite'), findsOneWidget);
  });

  testWidgets('trying again after that says why the data do not open, and the '
      'bar says what came of the restore once they do', (tester) async {
    folder.swapFailsWith = _held;
    await restoreThenLoad(tester, [_failed(), _failed(), readyStartup()]);

    await tryAgain(tester);
    expect(find.text(brokenDataText), findsOneWidget);
    expect(find.text(_notSwapped), findsNothing);

    await tryAgain(tester);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.text(_notSwapped), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets('a copy that took the place and does not open is told as any '
      'data, and the bar says that it came once it opens', (tester) async {
    await restoreThenLoad(tester, [_failed(), readyStartup()]);

    expect(find.text(brokenDataText), findsOneWidget);

    await tryAgain(tester);
    expect(find.text(yesterdayRestoredText), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a swap that failed, and that the opening ended, is told as '
      'one that went well', (tester) async {
    folder.swapFailsWith = _held;

    await restoreThenLoad(tester, [readyStartup(hasEndedSwap: true)]);

    expect(find.text(yesterdayRestoredText), findsOneWidget);
    expect(find.textContaining('não consegui'), findsNothing);
    expect(errors.errors, [_held]);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('and with a copy that does not open, as any data', (
    tester,
  ) async {
    folder.swapFailsWith = _held;

    await restoreThenLoad(tester, [_failed(hasEndedSwap: true)]);

    expect(find.text(brokenDataText), findsOneWidget);
  });

  testWidgets('each restore is told with its own copy', (tester) async {
    await restoreThenLoad(tester, [readyStartup(), readyStartup()]);
    await tester.pump(const Duration(seconds: 6));

    await pumpRestored(tester, copyOfToday);

    expect(find.textContaining('a cópia de 24/12, 08:12'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a copy also takes the place of data that did not open', (
    tester,
  ) async {
    await restoreThenLoad(tester, [
      readyStartup(),
    ], first: StartupFailed(backups: folder, reason: brokenDataText));

    expect(await folder.list(), hasLength(2));
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.text(yesterdayRestoredText), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('an opening that ends a swap that nobody asked for in this app '
      'says nothing of it', (tester) async {
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(hasEndedSwap: true),
    );

    await tryAgain(tester);

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byKey(const ValueKey('ground')), findsOneWidget);
    expect(find.textContaining('restaurei'), findsNothing);
  });
}
