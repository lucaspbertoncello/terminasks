import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/shared/tag/routine_tag.dart';

import '../../support/cursor/framed_card.dart';
import '../../support/database/routine_form_scene.dart';
import '../../support/input/click_on.dart';
import '../../support/input/press_character.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/pump/pump_week.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';
import '../../support/tasks/sample_task.dart';

const String _title = 'Regar as plantas';
const String _newTitle = 'Podar a roseira';

/// Shows the app with a routine of every day, and the form of today's open.
Future<void> _openFixed(WidgetTester tester) async {
  await pumpDay(tester, parts: [samplePart()], categories: [waterCategory]);
  await openTask(tester, todayRoutineId);
}

/// Clicks on [parts] of the form, one after the other, and lets it close.
Future<void> _click(WidgetTester tester, List<String> parts) async {
  for (final part in parts) {
    await clickOn(tester, formPart(part));
    await settleLayer(tester);
  }
  expect(formBox, findsNothing);
}

/// The titles on the board of each of [dates], days of December.
Future<Map<int, List<String>>> _titlesOn(
  WidgetTester tester,
  List<int> dates,
) async {
  final titles = <int, List<String>>{};
  for (final date in dates) {
    await openDayTab(tester, Day(2026, 12, date));
    titles[date] = cardTitles(tester);
  }
  return titles;
}

void main() {
  testWidgets('a new one of every day is on today and on tomorrow, as fixa, '
      'and lights no dot', (tester) async {
    final saturday = Day(2026, 12, 26);
    await pumpDay(tester, tasks: [sampleTask().copyWith(day: saturday)]);

    await pressCharacter(tester, 'n');
    await settleLayer(tester);
    await writeText(tester, _newTitle);
    await _click(tester, ['repeat:every', 'submit']);

    expect(cardTitles(tester), [_newTitle]);
    expect(find.byType(RoutineTag), findsOneWidget);
    expect(dayDot(Day(2026, 12, 25)), findsNothing);
    // The one of an ordinary task.
    expect(dayDot(saturday), findsOneWidget);
    expect(await _titlesOn(tester, [25]), {
      25: [_newTitle],
    });
    expect(find.byType(RoutineTag), findsOneWidget);
  }, variant: onWindows);

  testWidgets('another title só neste dia changes today alone', (tester) async {
    await _openFixed(tester);
    await writeText(tester, _newTitle);

    await _click(tester, ['onlyThisDay']);

    expect(await _titlesOn(tester, [23, 24, 25]), {
      23: [_title],
      24: [_newTitle],
      25: [_title],
    });
  }, variant: onWindows);

  testWidgets('another title em todos changes from today on, and yesterday '
      'stays', (tester) async {
    await _openFixed(tester);
    await writeText(tester, _newTitle);

    await _click(tester, ['submit']);

    expect(await _titlesOn(tester, [23, 24, 25]), {
      23: [_title],
      24: [_newTitle],
      25: [_newTitle],
    });
  }, variant: onWindows);

  testWidgets('from every day to seg a sex, the weekend is without it', (
    tester,
  ) async {
    await _openFixed(tester);

    await _click(tester, ['repeat:week', 'submit']);

    expect(await _titlesOn(tester, [24, 25, 26, 27]), {
      24: [_title],
      25: [_title],
      26: <String>[],
      27: <String>[],
    });
  }, variant: onWindows);

  testWidgets('with não repete, today keeps an ordinary task and tomorrow has '
      'nothing', (tester) async {
    await _openFixed(tester);

    await _click(tester, ['repeat:none', 'submit']);

    expect(cardTitles(tester), [_title]);
    expect(find.byType(RoutineTag), findsNothing);
    expect(await _titlesOn(tester, [25, 23]), {
      25: <String>[],
      23: [_title],
    });
    expect(find.byType(RoutineTag), findsOneWidget);
  }, variant: onWindows);

  testWidgets('an ordinary task that gets todo dia keeps its card, which stays '
      'selected and says fixa', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    final card = tester.element(cardPart('t1'));
    expect(find.byType(RoutineTag), findsNothing);
    await openTask(tester, 't1');

    await _click(tester, ['repeat:every', 'submit']);

    expect(tester.element(cardPart('t1')), same(card));
    expect(
      find.descendant(of: cardPart('t1'), matching: find.byType(RoutineTag)),
      findsOneWidget,
    );
    expect(cardTitles(tester), [_title]);
    expect(container.read(selectedTaskProvider), 't1');
    expect(await isFramed(tester, 't1'), isTrue);
    expect(await _titlesOn(tester, [25]), {
      25: [_title],
    });
  }, variant: onWindows);
}
