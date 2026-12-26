import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

// The parts that take the focus, in the order of Tab, in the form of a fixed
// task on chosen days: its day is not one of them.
const List<String> _order = [
  'close',
  'titleField',
  'descriptionField',
  'noteField',
  'startField',
  'endField',
  'preset:0',
  'preset:1',
  'preset:2',
  'preset:3',
  'preset:4',
  'repeat:none',
  'repeat:every',
  'repeat:week',
  'repeat:pick',
  'weekday:1',
  'weekday:2',
  'weekday:3',
  'weekday:4',
  'weekday:5',
  'weekday:6',
  'weekday:7',
  'priority:2',
  'categoryField',
  'delete',
  'cancel',
  'onlyThisDay',
  'submit',
];

/// The name in [_order] of what has the focus.
String _focused(WidgetTester tester) {
  return _order.singleWhere(
    (name) =>
        formPart(name).evaluate().isNotEmpty &&
        hasFocus(tester, formPart(name)),
    orElse: () => 'nothing',
  );
}

/// Goes with Tab until the part [name] has the focus.
Future<void> _tabTo(WidgetTester tester, String name) async {
  for (var press = 0; press < _order.length; press++) {
    if (_focused(tester) == name) {
      return;
    }
    await pressTab(tester);
  }
}

void main() {
  testWidgets('Tab goes around the form of a fixed task in its order', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: routineForm('gym'));
    final visited = <String>[];

    for (var press = 0; press < _order.length; press++) {
      await pressTab(tester);
      visited.add(_focused(tester));
    }

    expect(visited, [..._order.skip(2), ..._order.take(2)]);
  }, variant: onWindows);

  for (final (part, asked) in [
    ('repeat:every', 'repeat everyDay'),
    ('weekday:2', 'weekday 2'),
  ]) {
    testWidgets('Enter and Space on $part choose, and save nothing', (
      tester,
    ) async {
      final shown = await pumpTaskForm(tester, form: routineForm('gym'));
      await _tabTo(tester, part);
      // What the hours told on the way.
      shown.log.clear();

      await pressInForm(tester, LogicalKeyboardKey.enter);
      await pressInForm(tester, LogicalKeyboardKey.space);

      expect(shown.log, [asked, asked]);
    }, variant: onWindows);
  }
}
