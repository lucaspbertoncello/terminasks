import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure_text.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

import '../support/database/refused_writes.dart';
import '../support/input/click_on.dart';
import '../support/look/today_scene.dart';
import '../support/motion/flying_cards.dart';
import '../support/pixels/ground_of.dart';
import '../support/pixels/style_of.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_week.dart';
import '../support/tasks/sample_task.dart';

final Finder _dot = dayDot(measuredDay);

/// What is inside the column of [status].
Finder _inColumn(TaskStatus status, Finder what) {
  return find.descendant(of: columnOf(status), matching: what);
}

/// The count that the column of [status] shows.
String? _countOf(WidgetTester tester, TaskStatus status) {
  final count = find.byKey(const ValueKey('count'));
  final text = find.descendant(
    of: _inColumn(status, count),
    matching: find.byType(Text),
  );
  return tester.widget<Text>(text).data;
}

void main() {
  testWidgets('completing the only open task of the day moves its card, the '
      'counts and the summary, and takes the dot of the day', (tester) async {
    await pumpDay(tester, tasks: [sampleTask()]);
    expect(_dot, findsOneWidget);
    expect(_countOf(tester, TaskStatus.todo), '1');
    expect(find.text('0 de 1'), findsOneWidget);

    await clickOn(tester, cardPart('t1', 'box'));
    await waitForDatabase(tester);

    expect(_inColumn(TaskStatus.done, cardPart('t1')), findsOneWidget);
    expect(_countOf(tester, TaskStatus.todo), '0');
    expect(_countOf(tester, TaskStatus.done), '1');
    expect(find.text('1 de 1'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(_dot, findsNothing);

    await tester.pump(wholeFlight);
    expect(_inColumn(TaskStatus.done, cardPart('t1')), findsOneWidget);
    expect(flyingCopy('t1'), findsNothing);
    expect(isVeiled(tester, cardPart('t1')), isFalse);
  });

  testWidgets('completing the late tasks leaves the dot of an ordinary day', (
    tester,
  ) async {
    final scene = todayScene();
    final theme = TerminalThemeData(
      tone: Tone.dark,
      font: AppFont.geist,
      pixelRatio: 1,
      isMotionReduced: false,
    );
    await pumpDay(
      tester,
      categories: scene.categories,
      tasks: scene.tasks,
      book: scene.book,
    );
    expect(groundOf(tester, _dot), theme.tints.lateDotOnAccent);

    for (final id in ['books', 'filter']) {
      expect(groundOf(tester, _dot), theme.tints.lateDotOnAccent);
      await clickOn(tester, cardPart(id, 'box'));
      await waitForDatabase(tester);
      await tester.pump(wholeFlight);
    }

    expect(groundOf(tester, _dot), theme.colors.onAccent);
    expect(columnOf(TaskStatus.late), findsNothing);
  });

  testWidgets('a refused write leaves the card where it is, and the status bar '
      'says why for 7 s', (tester) async {
    final reason = writeFailureText(
      const WriteFailure(isDiskFull: false, cause: 'refused'),
    );
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await tester.runAsync(
      () => refuseChanges(container.read(appDatabaseProvider), 't1'),
    );

    await clickOn(tester, cardPart('t1', 'box'));
    await waitForDatabase(tester);

    expect(_inColumn(TaskStatus.todo, cardPart('t1')), findsOneWidget);
    expect(find.text('0 de 1'), findsOneWidget);
    expect(_dot, findsOneWidget);
    expect(styleOf(tester, reason)?.color, clayPalette(Tone.dark).red);

    await tester.pump(const Duration(milliseconds: 6999));
    expect(find.text(reason), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(reason), findsNothing);
  });
}
