import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

// The parts that take the focus, in the order of Tab, in the form of a task.
const List<String> _order = [
  'close',
  'titleField',
  'descriptionField',
  'noteField',
  'dayField',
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
  'priority:3',
  'categoryField',
  'delete',
  'cancel',
  'submit',
];

/// The name in [order] of what has the focus.
String _focused(WidgetTester tester, List<String> order) {
  return order.singleWhere(
    (name) =>
        formPart(name).evaluate().isNotEmpty &&
        hasFocus(tester, formPart(name)),
    orElse: () => 'nothing',
  );
}

Future<void> _pressShiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await pressTab(tester);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
}

TextSelection _selection(WidgetTester tester, String field) {
  return tester.widget<EditableText>(formEditable(field)).controller.selection;
}

void main() {
  // In the smallest window the body scrolls, and its end is under the foot.
  for (final (name, size, isMissing) in [
    ('', const Size(1920, 1080), false),
    (', also with the body scrolled', const Size(980, 640), true),
  ]) {
    testWidgets('Tab goes around the dialog in its order$name', (tester) async {
      await pumpTaskForm(
        tester,
        form: essayForm().copyWith(isTitleMissing: isMissing),
        physicalSize: size,
      );
      final visited = <String>[_focused(tester, _order)];

      for (var press = 0; press < _order.length; press++) {
        await pressTab(tester);
        visited.add(_focused(tester, _order));
      }

      expect(visited, [..._order.skip(1), _order.first, _order[1]]);
    }, variant: onWindows);
  }

  testWidgets('Shift+Tab goes the other way around', (tester) async {
    await pumpTaskForm(tester, form: essayForm());
    final visited = <String>[];

    for (var press = 0; press < _order.length; press++) {
      await _pressShiftTab(tester);
      visited.add(_focused(tester, _order));
    }

    expect(visited, [_order.first, ..._order.reversed.take(_order.length - 1)]);
  }, variant: onWindows);

  testWidgets('with the question open, excluir and manter take the place of '
      'excluir', (tester) async {
    await pumpTaskForm(tester, form: essayForm());
    await tester.tap(formPart('delete'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    final order = [
      ..._order.take(_order.indexOf('delete')),
      'deleteConfirm',
      'deleteKeep',
      'cancel',
      'submit',
    ];

    expect(_focused(tester, order), 'deleteConfirm');
    for (final name in ['deleteKeep', 'cancel', 'submit', 'close']) {
      await pressTab(tester);
      expect(_focused(tester, order), name);
    }
  }, variant: onWindows);

  for (final field in ['titleField', 'startField', 'endField']) {
    testWidgets('$field reached by Tab or Shift+Tab has all its text '
        'selected', (tester) async {
      final shown = await pumpTaskForm(tester, form: essayForm());
      final at = _order.indexOf(field);

      for (final isBack in [false, true]) {
        shown.titleFocus.requestFocus();
        await tester.pump();
        // From the neighbour before it, or from the one after it.
        final steps = isBack ? (at + 1) - 1 : at - 1 + _order.length;
        for (var press = 0; press < steps % _order.length; press++) {
          await pressTab(tester);
        }
        if (isBack) {
          await _pressShiftTab(tester);
        }
        if (field == 'titleField' && !isBack) {
          // The title already had the focus: go out and come back.
          await pressTab(tester);
          await _pressShiftTab(tester);
        }

        expect(_focused(tester, _order), field);
        final text = tester.widget<EditableText>(formEditable(field));
        expect(
          _selection(tester, field),
          TextSelection(
            baseOffset: 0,
            extentOffset: text.controller.text.length,
          ),
          reason: isBack ? 'by Shift+Tab' : 'by Tab',
        );
      }
    }, variant: onWindows);
  }

  testWidgets('a field reached by a click or by the code has nothing '
      'selected', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    expect(_selection(tester, 'titleField').isCollapsed, isTrue);

    await tester.tap(formEditable('startField'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(_selection(tester, 'startField').isCollapsed, isTrue);

    shown.titleFocus.requestFocus();
    await tester.pump();
    expect(_selection(tester, 'titleField').isCollapsed, isTrue);
  }, variant: onWindows);

  testWidgets('the description reached by Tab keeps its selection', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: essayForm());

    await pressTab(tester);

    expect(_focused(tester, _order), 'descriptionField');
    expect(_selection(tester, 'descriptionField').isCollapsed, isTrue);
  }, variant: onWindows);
}
