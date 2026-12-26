import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/backup/restore_backup_provider.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/startup/startup_failure_screen.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../support/backup/day_copies.dart';
import '../../support/backup/restore_texts.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/fakes/held_backup_folder.dart';
import '../../support/fakes/recorded_errors.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_gate.dart';
import '../../support/pump/pump_restore.dart';

void main() {
  late WatchedDatabase before;
  late WatchedDatabase after;
  late HeldBackupFolder folder;
  late RecordedErrors errors;
  late int loads;

  setUp(() {
    before = WatchedDatabase();
    after = WatchedDatabase();
    errors = RecordedErrors();
    loads = 0;
    addTearDown(after.close);
  });

  Future<StartupResult> load() async {
    loads++;
    return readyStartup(database: after, tone: Tone.light, font: AppFont.plex);
  }

  Future<void> pumpOpenApp(
    WidgetTester tester, {
    void Function(AppSound sound)? playSound,
  }) async {
    // Not in the setUp: what it holds would then not follow the clock of the
    // test.
    folder = HeldBackupFolder(data: before);
    await pumpGate(
      tester,
      first: readyStartup(database: before, backups: folder),
      load: load,
      errors: errors,
      playSound: playSound ?? (_) {},
    );
    await waitForDatabase(tester);
  }

  testWidgets('while the copy takes the place of the data there is only the '
      'frame of the window, as the app was', (tester) async {
    await pumpOpenApp(tester);

    await askToRestore(
      tester,
      copyOfYesterday,
      tone: Tone.light,
      font: AppFont.plex,
    );

    expect(find.byType(AppShell), findsNothing);
    expect(find.byType(StartupFailureScreen), findsNothing);
    expect(find.byKey(const ValueKey('titleBar')), findsOneWidget);
    expect(find.byKey(const ValueKey('statusBar')), findsNothing);
    expect(
      groundOf(tester, find.byKey(const ValueKey('ground'))),
      clayPalette(Tone.light).bg,
    );
    final frame = tester.element(find.byType(WindowFrame));
    expect(TerminalTheme.of(frame).font, AppFont.plex);

    folder.gate.complete();
    await waitForDatabase(tester);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('the database closes after the app let go of it, and before '
      'the swap', (tester) async {
    await pumpOpenApp(tester);
    final providers = tester.container();
    var closesWhenLetGo = -1;
    providers.read(_leaving(() => closesWhenLetGo = before.closes));

    await askToRestore(tester, copyOfYesterday);
    await waitForDatabase(tester);

    expect(closesWhenLetGo, 0);
    expect(folder.closesAtSwap, [1]);
    expect(loads, 0);

    folder.gate.complete();
    await waitForDatabase(tester);
    expect(loads, 1);
    expect(before.closes, 1);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('the app comes back with what it loads, says which copy came '
      'for 6 s, and makes no sound', (tester) async {
    final played = <AppSound>[];
    await pumpOpenApp(tester, playSound: played.add);
    folder.gate.complete();

    await pumpRestored(tester, copyOfYesterday);

    final shell = TerminalTheme.of(tester.element(find.byType(AppShell)));
    expect((shell.tone, shell.font), (Tone.light, AppFont.plex));
    expect(after.closes, 0);
    expect(errors.all, isEmpty);
    expect(played, isEmpty);

    expect(find.text(yesterdayRestoredText), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text(yesterdayRestoredText), findsNothing);
  });

  testWidgets('another request in the middle of a swap is ignored', (
    tester,
  ) async {
    await pumpOpenApp(tester);
    final restore = tester.container().read(restoreBackupProvider);
    await askToRestore(tester, copyOfYesterday);

    await restore(copyOfToday, tone: Tone.dark, font: AppFont.geist);
    await waitForDatabase(tester);
    expect(folder.closesAtSwap, hasLength(1));

    folder.gate.complete();
    await waitForDatabase(tester);
    expect(folder.closesAtSwap, hasLength(1));
    expect(loads, 1);
    expect(find.text(yesterdayRestoredText), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a restore asked while the data load again is ignored', (
    tester,
  ) async {
    final loaded = Completer<StartupResult>();
    // It would say so.
    final folder = FakeBackupFolder()
      ..swapFailsWith = const RestoreFailure(RestoreProblem.inUse);
    await pumpGate(
      tester,
      first: StartupFailed(backups: folder, reason: brokenDataText),
      load: () => loaded.future,
      errors: errors,
    );
    await tester.tap(find.text('tentar de novo'));
    await tester.pump();

    await pumpRestored(tester, copyOfYesterday);
    expect(find.byType(StartupFailureScreen), findsOneWidget);
    expect(errors.all, isEmpty);

    loaded.complete(readyStartup());
    await waitForDatabase(tester);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.text(notSwappedBecause(inUseText)), findsNothing);
  });

  testWidgets('leaving the screen in the middle closes both databases, each '
      'once', (tester) async {
    await pumpOpenApp(tester);
    await askToRestore(tester, copyOfYesterday);

    await tester.pumpWidget(const SizedBox());
    folder.gate.complete();
    await waitForDatabase(tester);

    expect(before.closes, 1);
    expect(after.closes, loads);
    expect(errors.all, isEmpty);
  });
}

/// A provider that calls [onLeave] when the app lets go of it.
Provider<void> _leaving(void Function() onLeave) {
  return Provider((ref) => ref.onDispose(onLeave));
}
