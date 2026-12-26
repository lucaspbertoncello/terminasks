import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';

import '../../database/refused_writes.dart';
import '../../input/click_on.dart';
import '../../input/press_tab.dart';
import '../../pump/pump_calendar.dart';
import '../../pump/pump_cards.dart';
import '../../pump/pump_view_switcher.dart';
import '../../pump/pump_week.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `board` that neither move nor delete a task, but
/// for the ones of [boardStepsInARow] and [dayStepsInARow].
final MomentSteps boardSteps = {
  'selectFirst': MomentStep(press('j')),
  'selectNext': MomentStep(press('j'), before: goToTask('budget')),
  'selectPastEnd': MomentStep(
    press('j'),
    before: inOrder([goToTask('bill'), press('G')]),
  ),
  'openCard': const MomentStep(_clickTwice),
  'focusCard': const MomentStep(_tabToCard),
  'shiftPastFirst': MomentStep(
    pressShifted(LogicalKeyboardKey.arrowLeft),
    before: goToTask('books'),
  ),
  'shiftPastLast': MomentStep(
    pressShifted(LogicalKeyboardKey.arrowRight),
    before: goToTask('run'),
  ),
  'calendarDay': MomentStep(
    click(calendarDay(Day(2026, 12, 16))),
    before: _openCalendar,
  ),
  'tone': MomentStep(press('c')),
  'view': MomentStep(press('v')),
  'viewButton': MomentStep(click(viewOption(AppView.agenda))),
  'saveRefused': MomentStep(
    press('x'),
    before: inOrder([goToTask('budget'), _refuseTasks]),
  ),
};

/// The moments of the group `board` that leave the board as they found it, or
/// begin where the one before them ended.
final MomentSteps boardStepsInARow = {
  'toggleWithoutCard': MomentStep(press('x')),
  'editWithoutCard': MomentStep(press('e')),
  'deleteWithoutCard': MomentStep(press('d')),
  'shiftWithoutCard': MomentStep(pressShifted(LogicalKeyboardKey.arrowRight)),
  'todayOnToday': MomentStep(press('t')),
  'calendarOpen': MomentStep(_openCalendar),
  'calendarMonth': MomentStep(click(calendarPart('next'))),
  'calendarClose': MomentStep(_escape),
  'helpOpen': MomentStep(press('?')),
  'helpClose': MomentStep(_escape),
  'pressCard': MomentStep(click(_budget)),
  'pressSelectedCard': MomentStep(click(_budget)),
  'deleteAsk': MomentStep(press('d')),
  'deleteNo': MomentStep(_escape),
  'letGo': MomentStep(_escape),
};

/// The moments of the group `board` that go from one day to another.
final MomentSteps dayStepsInARow = {
  'dayTab': MomentStep(_openTab(25)),
  'dayNext': MomentStep(press(']')),
  'weekNext': MomentStep(press('}')),
  'weekday': MomentStep(press('5')),
  'weekArrow': MomentStep(click(weekPart('weekNext'))),
  'todayFromAway': MomentStep(press('t')),
};

final Finder _budget = cardPart('budget', 'title');

final MomentAct _escape = pressKey(LogicalKeyboardKey.escape);

final MomentAct _openCalendar = click(boardDate);

// More than there is to go through before the first card.
const int _manyTabs = 60;

MomentAct _openTab(int day) {
  return click(weekPart('day:${Day(2026, 12, day).code}'));
}

Future<void> _clickTwice(WidgetTester tester) async {
  await clickOn(tester, _budget);
  await clickOn(tester, _budget);
}

Future<void> _tabToCard(WidgetTester tester) async {
  bool isOnCard() => FocusManager.instance.primaryFocus is CardFocusNode;
  for (var tab = 0; tab < _manyTabs && !isOnCard(); tab++) {
    await pressTab(tester);
  }
  expect(isOnCard(), isTrue);
}

Future<void> _refuseTasks(WidgetTester tester) {
  final database = tester.container().read(appDatabaseProvider);
  return tester.runAsync(() => refuseWrites(database, 'tasks'));
}
