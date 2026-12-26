import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';

import '../../pump/pump_filter_bar.dart';
import '../../pump/pump_layers.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `filters`, but for the ones of
/// [filterStepsInARow].
final MomentSteps filterSteps = {
  'filterChoose': MomentStep(click(_high), before: _openList),
  'filterAll': MomentStep(click(filterOption(0)), before: _filter),
  'filterClear': MomentStep(press('F'), before: _filter),
  'filterClearButton': MomentStep(
    click(filterPart('clearFilters')),
    before: _filter,
  ),
  'search': MomentStep(_write, before: press('/')),
  // The system tells a field of one line about Enter in this way.
  'searchEnter': MomentStep(
    (tester) => tester.testTextInput.receiveAction(TextInputAction.done),
    before: _search,
  ),
  'searchEsc': MomentStep(pressKey(LogicalKeyboardKey.escape), before: _search),
};

/// The moments of the group `filters` that choose nothing.
final MomentSteps filterStepsInARow = {
  'filterClearNone': MomentStep(press('F')),
  'filterOpen': MomentStep(_openList),
  'filterCloseAgain': MomentStep(_openList),
  'filterKey': MomentStep(press('f')),
  'filterCloseEsc': MomentStep(pressKey(LogicalKeyboardKey.escape)),
};

final MomentAct _openList = click(filterButton(FilterFacet.priority));

// The second priority, below the line of all of them.
final Finder _high = filterOption(2);

final MomentAct _filter = inOrder([_openList, click(_high)]);

final MomentAct _search = inOrder([press('/'), _write]);

Future<void> _write(WidgetTester tester) => writeText(tester, 'ceia');
