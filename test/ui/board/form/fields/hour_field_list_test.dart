import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/input/press_with_control.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

final Finder _list = formPart('picker');

void main() {
  testWidgets('it opens when Tab brings the focus and closes when Tab takes it '
      'away', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    for (var press = 0; press < 4; press++) {
      await pressTab(tester);
    }
    await tester.pumpAndSettle();
    expect(hasFocus(tester, formPart('startField')), isTrue);
    expect(formPart('time:14:00'), findsOneWidget);
    expect(formPart('length'), findsNothing);

    // The end has a list of its own, which takes its place.
    await pressTab(tester);
    await tester.pumpAndSettle();
    expect(_list, findsOneWidget);
    expect(formPart('length'), findsWidgets);

    await pressTab(tester);
    await tester.pumpAndSettle();
    expect(_list, findsNothing);
    expect(shown.log, ['hold']);
  }, variant: onWindows);

  testWidgets('with the focus there already, a click opens it again', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'startField');
    await pressInForm(tester, LogicalKeyboardKey.escape);
    expect(_list, findsNothing);
    expect(hasFocus(tester, formPart('startField')), isTrue);

    await clickOnForm(tester, 'startField');

    expect(_list, findsOneWidget);
  }, variant: onWindows);

  testWidgets('a click on an hour writes it, closes the list and leaves the '
      'focus in the field', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'endField');

    await clickOnForm(tester, 'time:16:00');

    expect(shown.log, ['end 16:00']);
    expect(writtenInForm(tester, 'endField'), '16:00');
    expect(_list, findsNothing);
    expect(hasFocus(tester, formPart('endField')), isTrue);
  }, variant: onWindows);

  testWidgets('a click on the hour that is there already takes the place of '
      'what was being written', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'endField');
    await tester.enterText(formEditable('endField'), '18');

    await clickOnForm(tester, 'time:15:30');

    expect(shown.log, isEmpty);
    expect(writtenInForm(tester, 'endField'), '15:30');
  }, variant: onWindows);

  for (final isOpen in [true, false]) {
    final state = isOpen ? 'open' : 'closed';

    testWidgets('with the list $state the arrows go to the next quarter and to '
        'the one before, and leave it $state', (tester) async {
      final shown = await pumpTaskForm(tester, form: essayForm());
      await clickOnForm(tester, 'endField');
      if (!isOpen) {
        await pressInForm(tester, LogicalKeyboardKey.escape);
      }
      await tester.enterText(formEditable('endField'), '1607');

      await pressInForm(tester, LogicalKeyboardKey.arrowDown);
      expect(writtenInForm(tester, 'endField'), '16:15');
      await pressInForm(tester, LogicalKeyboardKey.arrowUp);

      expect(shown.log, ['end 16:15', 'end 16:00']);
      expect(writtenInForm(tester, 'endField'), '16:00');
      expect(_list, isOpen ? findsOneWidget : findsNothing);
    }, variant: onWindows);
  }

  testWidgets('from what is not an hour the arrows go on from the last good '
      'one', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'endField');
    await tester.enterText(formEditable('endField'), '99');

    await pressInForm(tester, LogicalKeyboardKey.arrowUp);

    expect(shown.log, ['end 15:15']);
  }, variant: onWindows);

  testWidgets('with no hour at all the arrows go on from 09:00', (
    tester,
  ) async {
    final shown = await pumpTaskForm(
      tester,
      form: essayForm().copyWith(start: () => null),
    );
    await clickOnForm(tester, 'startField');

    await pressInForm(tester, LogicalKeyboardKey.arrowDown);

    expect(shown.log, ['hold', 'start 09:15']);
  }, variant: onWindows);

  testWidgets('a held arrow goes on', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'endField');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(shown.log, ['end 15:45', 'end 16:00']);
  }, variant: onWindows);

  testWidgets('Enter takes the hour and closes the list without saving, and '
      'the next one saves', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'endField');
    await tester.enterText(formEditable('endField'), '18');

    await pressInForm(tester, LogicalKeyboardKey.enter);
    expect(shown.log, ['end 18:00']);
    expect(_list, findsNothing);
    expect(hasFocus(tester, formPart('endField')), isTrue);

    await pressInForm(tester, LogicalKeyboardKey.enter);
    expect(shown.log, ['end 18:00', 'save']);
  }, variant: onWindows);

  for (final isOpen in [true, false]) {
    testWidgets('with the list ${isOpen ? 'open' : 'closed'}, Ctrl+Enter takes '
        'the hour and goes on to who holds the dialog', (tester) async {
      final shown = await pumpTaskForm(tester, form: essayForm());
      await clickOnForm(tester, 'endField');
      if (!isOpen) {
        await pressInForm(tester, LogicalKeyboardKey.escape);
      }
      await tester.enterText(formEditable('endField'), '18');
      final heard = <LogicalKeyboardKey>[];
      KeyEventResult hear(KeyEvent event) {
        heard.add(event.logicalKey);
        return KeyEventResult.ignored;
      }

      // Hears what nobody inside took.
      FocusManager.instance.addLateKeyEventHandler(hear);
      addTearDown(() => FocusManager.instance.removeLateKeyEventHandler(hear));
      await pressWithControl(tester, LogicalKeyboardKey.enter);

      expect(shown.log, ['end 18:00']);
      expect(heard, contains(LogicalKeyboardKey.enter));
    }, variant: onWindows);
  }

  testWidgets('Esc closes only the list, and what was being written stays', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'endField');
    await tester.enterText(formEditable('endField'), '18');

    await pressInForm(tester, LogicalKeyboardKey.escape);

    expect(_list, findsNothing);
    expect(writtenInForm(tester, 'endField'), '18');
    expect(shown.log, isEmpty);
    expect(hasFocus(tester, formPart('endField')), isTrue);
  }, variant: onWindows);
}
