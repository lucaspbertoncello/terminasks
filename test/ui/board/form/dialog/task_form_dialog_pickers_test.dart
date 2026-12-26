import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/scroll_with_two_fingers.dart';
import '../../../../support/input/turn_wheel.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/form_body_rect.dart';
import '../../../../support/pump/pump_task_form.dart';

const Size _smallest = Size(980, 640);
const Offset _up = Offset(0, -30);

final Finder _list = formPart('picker');
final Finder _calendar = formPart('calendar');

void main() {
  testWidgets('one is open at a time', (tester) async {
    await pumpTaskForm(tester, form: essayForm());

    await clickOnForm(tester, 'dayField');
    expect(_calendar, findsOneWidget);

    await clickOnForm(tester, 'startField');
    expect(_calendar, findsNothing);
    expect(formPart('time:00:00'), findsOneWidget);

    await clickOnForm(tester, 'endField');
    expect(formPart('time:00:00'), findsNothing);
    expect(formPart('time:15:30'), findsOneWidget);

    await clickOnForm(tester, 'categoryField');
    expect(formPart('time:15:30'), findsNothing);
    expect(formPart('find'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a ready-made stretch closes the list', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'dayField');

    // Through the screen reader, which presses nothing outside of the list.
    tester.semantics.tap(find.semantics.byLabel('manhã'));
    await tester.pumpAndSettle();

    expect(shown.log, ['preset ${DayPreset.morning.name}']);
    expect(_calendar, findsNothing);
  }, variant: onWindows);

  // The day and the hour have the focus all the time. The category gives it to
  // the search, and only Esc, a choice and Tab bring it back.
  for (final (field, open, keepsFocus) in [
    ('dayField', 'calendar', true),
    ('startField', 'picker', true),
    ('categoryField', 'picker', false),
  ]) {
    testWidgets('a new size of the window closes what hangs from $field', (
      tester,
    ) async {
      await pumpTaskForm(tester, form: essayForm());
      await clickOnForm(tester, field);
      expect(formPart(open), findsOneWidget);

      tester.view.physicalSize = const Size(1900, 1000);
      await tester.pumpAndSettle();

      expect(formPart(open), findsNothing);
      expect(hasFocus(tester, formPart(field)), keepsFocus);
    }, variant: onWindows);

    for (final (name, scroll) in [
      (
        'the wheel over the body',
        (WidgetTester tester, Rect body) =>
            turnWheel(tester, body.topLeft + const Offset(4, 4), _up),
      ),
      (
        'the wheel over its bar',
        (WidgetTester tester, Rect body) =>
            turnWheel(tester, body.topRight + const Offset(5, 4), _up),
      ),
      (
        'two fingers over the body',
        (WidgetTester tester, Rect body) =>
            scrollWithTwoFingers(tester, body.topLeft + const Offset(4, 4)),
      ),
    ]) {
      testWidgets('$name closes what hangs from $field', (tester) async {
        await pumpTaskForm(tester, form: essayForm(), physicalSize: _smallest);
        final body = formBodyRect(tester);
        // To the end, where every field shows.
        await turnWheel(
          tester,
          body.topLeft + const Offset(4, 4),
          const Offset(0, 900),
        );
        await clickOnForm(tester, field);
        expect(formPart(open), findsOneWidget);

        await scroll(tester, body);
        await tester.pumpAndSettle();

        expect(formPart(open), findsNothing);
        expect(hasFocus(tester, formPart(field)), keepsFocus);
      }, variant: onWindows);
    }
  }

  testWidgets('the wheel over a list scrolls it and leaves it open', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'startField');
    final before = tester.getRect(formPart('time:14:00'));

    await turnWheel(tester, tester.getCenter(_list), const Offset(0, 40));

    expect(tester.getRect(formPart('time:14:00')).top, before.top - 40);
  }, variant: onWindows);

  testWidgets('a click on the foot saves with the hour that was being written '
      'and leaves nothing open', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'endField');
    await tester.enterText(formEditable('endField'), '18');

    await clickOnForm(tester, 'submit');

    expect(shown.log, ['end 18:00', 'save']);
    expect(_list, findsNothing);
  }, variant: onWindows);

  testWidgets('a click outside of the list does not give the focus to its '
      'button', (tester) async {
    await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'categoryField');

    await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(_list, findsNothing);
    expect(hasFocus(tester, formPart('categoryField')), isFalse);
  }, variant: onWindows);
}
