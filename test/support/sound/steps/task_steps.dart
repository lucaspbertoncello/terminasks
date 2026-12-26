import 'package:flutter/services.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../pump/pump_cards.dart';
import '../../pump/pump_filter_bar.dart';
import '../../pump/pump_week.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `board` in which a task of today changes its
/// column. A task that already changed goes back before it changes again.
final MomentSteps taskStepsInARow = {
  'toDoing': MomentStep(_forward, before: goToTask('budget')),
  'toTodo': MomentStep(_back, before: goToTask('letter')),
  'extremeToTodo': MomentStep(_back, before: goToTask('leak')),
  'complete': MomentStep(_toggle, before: goToTask('budget')),
  'pressBox': MomentStep(
    click(cardPart('budget', 'box')),
    before: _goBackWith('budget'),
  ),
  'pressMove': MomentStep(
    click(cardPart('budget', 'move')),
    before: _goBackWith('budget'),
  ),
  'completeExtreme': MomentStep(_toggle, before: goToTask('essay')),
  'completeLate': MomentStep(_toggle, before: goToTask('books')),
  'lateForward': MomentStep(_forward, before: _goBackWith('books')),
  'reopen': MomentStep(_toggle, before: goToTask('run')),
  'reopenExtreme': MomentStep(_toggle, before: goToTask('enroll')),
};

/// The moments of the group `board` in which a task of another day changes its
/// column, and then the ones of what the filter hides and of what is deleted.
final MomentSteps awayTaskStepsInARow = {
  'completeAhead': MomentStep(_toggle, before: _goToDay(25, 'lunch')),
  'startAhead': MomentStep(_forward, before: _goToDay(26, 'bike')),
  'reopenBehind': MomentStep(_toggle, before: _goToDay(23, 'report')),
  'completeFiltered': MomentStep(
    _toggle,
    before: inOrder([
      press('t'),
      click(filterButton(FilterFacet.status)),
      click(filterOption(2)),
      pressKey(LogicalKeyboardKey.escape),
      goToTask('budget'),
    ]),
  ),
  'deleteYes': MomentStep(
    press('s'),
    before: inOrder([goToTask('dinner'), press('d')]),
  ),
};

final MomentAct _forward = pressShifted(LogicalKeyboardKey.arrowRight);
final MomentAct _back = pressShifted(LogicalKeyboardKey.arrowLeft);
final MomentAct _toggle = press('x');

/// Reopens the task [id].
MomentAct _goBackWith(String id) => inOrder([goToTask(id), _toggle]);

/// Opens the [day] of december and selects the task [id].
MomentAct _goToDay(int day, String id) {
  final tab = weekPart('day:${Day(2026, 12, day).code}');
  return inOrder([click(tab), goToTask(id)]);
}
