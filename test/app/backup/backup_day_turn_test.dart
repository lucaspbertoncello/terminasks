import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_gate.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

import '../../support/clock/moved_clock.dart';
import '../../support/database/fill_board.dart';
import '../../support/fakes/fake_app_window.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/fakes/recorded_errors.dart';
import '../../support/motion/day_scene.dart';
import '../../support/motion/last_minute.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_gate.dart';
import '../../support/pump/pump_themed.dart';

void main() {
  testWidgets('the day that turns with the app open has its own copy '
      'made', (tester) async {
    useScreen(tester);
    final clock = MovedClock(lastMinute);
    final folder = FakeBackupFolder();
    final errors = RecordedErrors();
    final database = WatchedDatabase();
    await tester.runAsync(
      () => fillBoard(database, tasks: lastTasks, now: clock.read),
    );
    await tester.pumpWidget(
      StartupGate(
        first: readyStartup(database: database, backups: folder),
        load: () => throw StateError('Nobody asked to load again.'),
        now: clock.read,
        asksForLessMotion: () => false,
        window: FakeAppWindow(),
        report: errors.report,
        playSound: (_) {},
      ),
    );
    await waitForDatabase(tester);
    expect(folder.written, isEmpty);

    await clock.pass(tester, midnight);
    await waitForDatabase(tester);
    await settleTurn(tester);

    expect(tester.container().read(todayProvider), friday);
    expect([for (final copy in folder.written) copy.day], [friday]);
    expect(errors.all, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });
}
