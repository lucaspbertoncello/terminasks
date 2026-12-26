import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_gate.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/version/app_build.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';
import 'package:terminasks/ui/board/tasks/week_tasks_provider.dart';

import '../../support/database/fill_board.dart';
import '../../support/database/startup_file.dart';
import '../../support/fakes/fake_app_window.dart';
import '../../support/fakes/fake_link_opener.dart';
import '../../support/fakes/fake_secret_store.dart';
import '../../support/input/click_on.dart';
import '../../support/input/press_character.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/pump/pump_themed.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';

const String _title = 'Regar as plantas';
const String _ofAll = 'Podar a roseira';
const String _ofOneDay = 'Adubar a roseira';

/// What the app has in memory of the routines and of the open week.
typedef _Seen = ({List<RoutinePart> parts, Set<Task> tasks});

void main() {
  testWidgets('a routine in two parts, a day changed by hand and a deleted one '
      'are the same when the app opens again', (tester) async {
    useScreen(tester);
    final file = StartupFile();

    // The database answers from another isolate, in real time.
    await tester.runAsync(() async {
      final first = await file.loadReady();
      await fillBoard(
        first.database,
        parts: [samplePart()],
        categories: [waterCategory],
        now: () => measuredMoment,
      );
      await _show(tester, file, first);
      await _waitForTitles(tester, [_title]);
      await _rename(tester, _ofAll, button: 'submit');
      await pressCharacter(tester, ']');
      await _waitForTitles(tester, [_ofAll]);
      await _rename(tester, _ofOneDay, button: 'onlyThisDay');
      await pressCharacter(tester, ']');
      await _waitForTitles(tester, [_ofAll]);
      await pressCharacter(tester, 'j');
      await pressCharacter(tester, 'd');
      await pressCharacter(tester, 's');
      await _waitForTitles(tester, []);
      final before = _seen(tester);
      await _close(tester, first);

      final second = await file.loadReady();
      await _show(tester, file, second);
      await _waitForTitles(tester, [_ofAll]);

      final after = _seen(tester);
      expect(after.parts, before.parts);
      expect(after.tasks, before.tasks);
      expect(after.parts, hasLength(2));
      expect(
        {for (final task in after.tasks) task.day.dayOfMonth: task.title},
        {
          for (final date in [21, 22, 23]) date: _title,
          24: _ofAll,
          25: _ofOneDay,
          27: _ofAll,
        },
      );
      await _close(tester, second);
    });
  });
}

/// Shows the app over what came out of [file], as `main` does.
Future<void> _show(WidgetTester tester, StartupFile file, StartupReady ready) {
  return tester.pumpWidget(
    StartupGate(
      first: ready,
      load: file.load,
      now: () => measuredMoment,
      asksForLessMotion: () => false,
      window: FakeAppWindow(),
      report: file.errors.report,
      playSound: (_) {},
      openLink: FakeLinkOpener().open,
      vault: FakeSecretStore(),
      appBuild: const AppBuild.test(),
      readLatestVersion: () async => null,
    ),
  );
}

/// Takes the app off the screen and waits until nothing holds the file.
Future<void> _close(WidgetTester tester, StartupReady ready) async {
  await tester.pumpWidget(const SizedBox());
  await ready.database.close();
}

/// Writes [title] in the form of the only card, by the keyboard, and saves it
/// with [button].
Future<void> _rename(
  WidgetTester tester,
  String title, {
  required String button,
}) async {
  await pressCharacter(tester, 'j');
  await pressCharacter(tester, 'e');
  await _waitUntil(tester, () => formBox.evaluate().isNotEmpty);
  await writeText(tester, title);
  await clickOn(tester, formPart(button));
  await _waitUntil(tester, () => formBox.evaluate().isEmpty);
  await _waitForTitles(tester, [title]);
}

_Seen _seen(WidgetTester tester) {
  final container = tester.container();
  final monday = Day.of(measuredMoment).weekStart;
  return (
    parts: container.read(routinePartsProvider).requireValue,
    tasks: container.read(weekTasksProvider(monday)).requireValue.toSet(),
  );
}

Future<void> _waitForTitles(WidgetTester tester, List<String> titles) {
  return _waitUntil(tester, () {
    final shown = cardTitles(tester);
    return shown.length == titles.length && shown.toSet().containsAll(titles);
  });
}

Future<void> _waitUntil(WidgetTester tester, bool Function() isSo) async {
  final waited = Stopwatch()..start();
  // What was asked just before is not on the screen yet.
  do {
    if (waited.elapsed > const Duration(seconds: 10)) {
      fail('It did not come in 10 s. On the screen: ${cardTitles(tester)}');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 100));
  } while (!isSo());
}
