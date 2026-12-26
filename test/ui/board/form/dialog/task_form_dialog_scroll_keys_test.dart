import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';

import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

/// Shows the form in the smallest window, where its body scrolls.
Future<ShownTaskForm> _pump(WidgetTester tester) {
  return pumpTaskForm(
    tester,
    form: essayForm(),
    physicalSize: const Size(980, 640),
  );
}

ScrollPosition _scrollOf(WidgetTester tester) {
  return Scrollable.of(tester.element(formPart('dayField'))).position;
}

/// Tab, from the title, until the focus is in a part whose name starts with
/// [name].
Future<void> _tabTo(WidgetTester tester, String name) async {
  bool isThere() {
    final focused = FocusManager.instance.primaryFocus?.context;
    var isIn = false;
    focused?.visitAncestorElements((above) {
      isIn = switch (above.widget.key) {
        ValueKey<String>(:final value) => value.startsWith(name),
        _ => false,
      };
      return !isIn;
    });
    return isIn;
  }

  for (var tab = 0; tab < 30 && !isThere(); tab++) {
    await pressTab(tester);
  }
  expect(isThere(), isTrue, reason: name);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('from a button of its body, the keys scroll the form', (
    tester,
  ) async {
    await _pump(tester);
    await _tabTo(tester, 'categoryField');
    final scroll = _scrollOf(tester);

    await pressInForm(tester, LogicalKeyboardKey.home);
    expect(scroll.pixels, 0);
    await pressInForm(tester, LogicalKeyboardKey.end);
    expect(scroll.pixels, scroll.maxScrollExtent);
    expect(scroll.pixels, greaterThan(40));
    // Its own arrow is the one down, which opens the list.
    await pressInForm(tester, LogicalKeyboardKey.arrowUp);
    expect(scroll.pixels, scroll.maxScrollExtent - 40);
  }, variant: onWindows);

  testWidgets('the arrows of the day are of the day, and Page Down, which '
      'scrolls, closes its calendar as in a browser', (tester) async {
    final shown = await _pump(tester);
    await _tabTo(tester, 'dayField');
    final scroll = _scrollOf(tester);
    final before = scroll.pixels;

    await pressInForm(tester, LogicalKeyboardKey.space);
    expect(formPart('calendar'), findsOneWidget);
    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    expect(shown.form.value.day, essayForm().day.addDays(7));
    expect(scroll.pixels, before);
    expect(formPart('calendar'), findsOneWidget);

    await pressInForm(tester, LogicalKeyboardKey.pageDown);
    expect(scroll.pixels, greaterThan(before));
    expect(formPart('calendar'), findsNothing);
  }, variant: onWindows);

  testWidgets('a key that has nowhere to scroll closes nothing', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: essayForm());
    await _tabTo(tester, 'dayField');
    await pressInForm(tester, LogicalKeyboardKey.space);

    await pressInForm(tester, LogicalKeyboardKey.pageDown);

    expect(formPart('calendar'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('the arrows of the priority choose, and the list of categories '
      'keeps its own', (tester) async {
    final shown = await _pump(tester);
    await _tabTo(tester, 'priority:');
    final scroll = _scrollOf(tester);
    final before = scroll.pixels;
    final priority = shown.form.value.priority;

    await pressInForm(tester, LogicalKeyboardKey.arrowRight);
    expect(shown.form.value.priority, isNot(priority));
    expect(shown.form.value.priority, isA<TaskPriority>());
    expect(scroll.pixels, before);

    await _tabTo(tester, 'categoryField');
    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    expect(formPart('picker'), findsOneWidget);
    final open = scroll.pixels;
    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    await pressInForm(tester, LogicalKeyboardKey.pageUp);
    expect(scroll.pixels, open);
    expect(formPart('picker'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('from the foot, no key scrolls the body', (tester) async {
    await _pump(tester);
    await _tabTo(tester, 'submit');
    final before = _scrollOf(tester).pixels;

    await pressInForm(tester, LogicalKeyboardKey.home);
    await pressInForm(tester, LogicalKeyboardKey.pageUp);

    expect(_scrollOf(tester).pixels, before);
  }, variant: onWindows);
}
