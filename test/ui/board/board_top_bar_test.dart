import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/week/week_strip.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';

import '../../support/fakes/fake_app_window.dart';
import '../../support/input/click_on.dart';
import '../../support/oracle/layout_expectations.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_week.dart';

final Finder _todayButton = weekPart('todayButton');
final Finder _newTaskButton = weekPart('newTaskButton');

bool _isCompact(WidgetTester tester) {
  return tester.widget<WeekStrip>(find.byType(WeekStrip)).isCompact;
}

/// The parts of the bar from left to right, with the week of [monday].
List<Rect> _parts(WidgetTester tester, Day monday) => [
  for (final part in [
    weekPart('brand'),
    weekPart('weekPrevious'),
    for (var index = 0; index < 7; index++)
      weekPart('day:${monday.addDays(index).code}'),
    weekPart('weekNext'),
    _todayButton,
    _newTaskButton,
    find.bySemanticsLabel('minimizar'),
  ])
    tester.getRect(part),
];

void main() {
  testWidgets('a click on a day opens it', (tester) async {
    final container = await pumpDay(tester);

    await clickOn(tester, weekPart('day:2026-12-26'));
    await tester.pump();

    expect(container.read(openDayProvider), Day(2026, 12, 26));
    expect(find.text('sábado'), findsOneWidget);
  });

  testWidgets('hoje opens the day it is, also after it turned', (tester) async {
    final container = await pumpDay(tester);
    container.read(openDayProvider.notifier).open(Day(2027, 1, 20));
    container.read(todayProvider.notifier).turnTo(Day(2026, 12, 25));
    await waitForDatabase(tester);

    await clickOn(tester, _todayButton);
    await waitForDatabase(tester);

    expect(container.read(openDayProvider), Day(2026, 12, 25));
    expect(weekPart('day:2026-12-25'), findsOneWidget);
  });

  testWidgets('nova tarefa opens the form of a new task', (tester) async {
    final container = await pumpDay(tester);

    await clickOn(tester, _newTaskButton);

    expect(
      container.read(openLayerProvider),
      isA<TaskFormLayer>().having(
        (form) => form.target,
        'target',
        const NewTaskTarget(),
      ),
    );
  });

  testWidgets('the screen reader finds the week by its name', (tester) async {
    await pumpDay(tester);

    expect(find.semantics.byLabel('Dias da semana'), findsOne);
  });

  testWidgets('a wide window has the names of the days', (tester) async {
    await pumpDay(tester);

    expect(_isCompact(tester), isFalse);
  });

  testWidgets('what is empty between the parts moves the window', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    final window = container.read(appWindowProvider) as FakeAppWindow;
    final [previous, thursday, friday, next, today, newTask] = [
      for (final part in [
        'weekPrevious',
        'day:2026-12-24',
        'day:2026-12-25',
        'weekNext',
        'todayButton',
        'newTaskButton',
      ])
        tester.getRect(weekPart(part)),
    ];
    final monday = tester.getRect(weekPart('day:2026-12-21'));

    for (final place in [
      (next.centerRight + today.centerLeft) / 2,
      (today.centerRight + newTask.centerLeft) / 2,
      (previous.centerRight + monday.centerLeft) / 2,
      (thursday.centerRight + friday.centerLeft) / 2,
      // Above it is the edge that resizes the window.
      thursday.bottomCenter + const Offset(0, 3),
    ]) {
      window.calls.clear();
      await tester.dragFrom(
        place,
        const Offset(30, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(kDoubleTapMinTime);
      expect(window.calls, ['startDragging'], reason: '$place');
    }
  }, variant: onWindows);

  // The first week has no star, since today is not there.
  for (final monday in [Day(2026, 12, 14), measuredDay.weekStart]) {
    testWidgets('the names go as soon as the whole week does not fit, in the '
        'week of ${monday.code}', (tester) async {
      final container = await pumpDay(tester);
      container.read(openDayProvider.notifier).open(monday);
      await waitForDatabase(tester);
      final week = tester.getSize(find.byType(WeekStrip)).width;
      final room = tester.getSize(find.byType(LayoutBuilder).first).width;
      final narrowest = 1920 - (room - week);

      tester.view.physicalSize = Size(narrowest, 1080);
      await tester.pump();
      expect(_isCompact(tester), isFalse);

      tester.view.physicalSize = Size(narrowest - 1, 1080);
      await tester.pump();
      expect(_isCompact(tester), isTrue);
    }, variant: onWindows);
  }

  for (final pixelRatio in [1.0, 1.25, 1.5, 1.75, 2.0]) {
    // The first week has no star, since today is not there.
    for (final monday in [Day(2026, 12, 14), measuredDay.weekStart]) {
      testWidgets('in the smallest window nothing overlaps, at $pixelRatio, in '
          'the week of ${monday.code}', (tester) async {
        final container = await pumpDay(
          tester,
          physicalSize: const Size(980, 640) * pixelRatio,
          pixelRatio: pixelRatio,
        );
        container.read(openDayProvider.notifier).open(monday);
        await waitForDatabase(tester);
        // The days of another week come in from its side.
        await tester.pump(const Duration(seconds: 1));

        expect(_isCompact(tester), isTrue);
        final strip = find.byType(WeekStrip);
        expect(
          tester.getSize(strip).width,
          WeekStrip.width(
            TerminalTheme.of(tester.element(strip)).metrics,
            hasToday: monday == measuredDay.weekStart,
            isCompact: true,
          ),
        );
        final parts = _parts(tester, monday);
        for (var index = 1; index < parts.length; index++) {
          expect(
            parts[index].left,
            moreOrLessEquals(
              max(parts[index].left, parts[index - 1].right),
              epsilon: 0.001,
            ),
            reason: '$index',
          );
        }
        expectWholePixels([
          tester.getRect(_todayButton),
          tester.getRect(_newTaskButton),
          tester.getRect(weekPart('weekPrevious')),
        ], pixelRatio);
      }, variant: onWindows);
    }
  }
}
