import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/click_on.dart';
import '../../../../support/input/field_gestures.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';

final Finder _name = rowPart('a', 'name');

Future<void> _tab(WidgetTester tester) async {
  await pressTab(tester);
  await tester.pumpAndSettle();
}

void main() {
  for (final (answer, isAccepted, left) in [
    ('accepted', true, 'Quintal'),
    ('refused, which brings the saved one back', false, 'Casa'),
  ]) {
    testWidgets('Enter asks for the new name once and keeps the focus there, '
        'when it is $answer', (tester) async {
      final log = await pumpLoggedPanel(tester, isAccepted: isAccepted);
      await writeIn(tester, _name, 'Quintal');

      await pressEnterInField(tester);

      expect(log, ['rename a Quintal']);
      expect(hasFocus(tester, _name), isTrue);
      expect(textIn(tester, _name), left);
    }, variant: onWindows);
  }

  testWidgets('Tab asks for the new name and goes on', (tester) async {
    final log = await pumpLoggedPanel(tester);
    await writeIn(tester, _name, 'Quintal');

    await _tab(tester);

    expect(log, ['rename a Quintal']);
    expect(hasFocus(tester, rowPart('a', 'color:0')), isTrue);
  }, variant: onWindows);

  testWidgets('a click on nothing asks for the new name', (tester) async {
    final log = await pumpLoggedPanel(tester);
    await writeIn(tester, _name, 'Quintal');

    await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(log, ['rename a Quintal']);
    expect(hasFocus(tester, _name), isFalse);
  }, variant: onWindows);

  for (final (what, target, asked) in [
    ('a color of another line', rowPart('b', 'color:5'), 'recolor b red'),
    ('`excluir` of its line', rowPart('a', 'delete'), 'ask a'),
    ('`+ criar`', panelPart('create'), 'create '),
  ]) {
    testWidgets('a click on $what asks for the new name, and counts the first '
        'time', (tester) async {
      final log = await pumpLoggedPanel(tester);
      await writeIn(tester, _name, 'Quintal');

      await clickPart(tester, target);

      expect(log, ['rename a Quintal', asked]);
    }, variant: onWindows);
  }

  testWidgets('a click on another name asks for the new one and goes there', (
    tester,
  ) async {
    final log = await pumpLoggedPanel(tester);
    await writeIn(tester, _name, 'Quintal');

    await clickPart(tester, rowPart('b', 'name'));

    expect(log, ['rename a Quintal']);
    expect(hasFocus(tester, rowPart('b', 'name')), isTrue);
  }, variant: onWindows);

  testWidgets('Enter and then Tab ask for the new name once, also before the '
      'answer', (tester) async {
    final answer = Completer<bool>();
    final log = await pumpLoggedPanel(tester, rename: (_) => answer.future);
    await writeIn(tester, _name, 'Quintal');

    await pressEnterInField(tester);
    await _tab(tester);
    answer.complete(true);
    await tester.pumpAndSettle();
    await focusField(tester, _name);
    await _tab(tester);

    expect(log, ['rename a Quintal']);
  }, variant: onWindows);

  for (final written in ['Casa', '  Casa ']) {
    testWidgets('"$written" over the same name asks for nothing, and the saved '
        'one shows', (tester) async {
      final log = await pumpLoggedPanel(tester);
      await writeIn(tester, _name, written);

      await pressEnterInField(tester);
      await _tab(tester);

      expect(log, isEmpty);
      expect(textIn(tester, _name), 'Casa');
    }, variant: onWindows);
  }

  testWidgets('a refused name that is written again is asked for again', (
    tester,
  ) async {
    final log = await pumpLoggedPanel(tester, isAccepted: false);

    for (var time = 0; time < 2; time++) {
      await writeIn(tester, _name, 'Quintal');
      await pressEnterInField(tester);
    }

    expect(log, ['rename a Quintal', 'rename a Quintal']);
  }, variant: onWindows);

  testWidgets('the name before, written back while the new one is saved, is '
      'asked for too', (tester) async {
    final answer = Completer<bool>();
    final log = await pumpLoggedPanel(tester, rename: (_) => answer.future);
    await writeIn(tester, _name, 'Quintal');
    await pressEnterInField(tester);

    await writeIn(tester, _name, 'Casa');
    await _tab(tester);
    answer.complete(true);
    await tester.pumpAndSettle();

    expect(log, ['rename a Quintal', 'rename a Casa']);
    expect(textIn(tester, _name), 'Casa');
  }, variant: onWindows);

  testWidgets('going to another window asks for nothing, and on the way back '
      'the text is as it was', (tester) async {
    // In a test, the focus only follows the window after it is asked to.
    FocusManager.instance.listenToApplicationLifecycleChangesIfSupported();
    final log = await pumpLoggedPanel(tester);
    await writeIn(tester, _name, '');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, _name), isFalse);
    expect(log, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(log, isEmpty);
    expect(textIn(tester, _name), isEmpty);
    expect(hasFocus(tester, _name), isTrue);
    await _tab(tester);
    expect(log, ['rename a ']);
  }, variant: onWindows);

  testWidgets('a name that is saved with spaces around shows without them', (
    tester,
  ) async {
    await pumpLoggedPanel(tester);
    await writeIn(tester, _name, ' Quintal ');

    await clickOn(tester, panelPart('close'));
    await tester.pumpAndSettle();

    expect(textIn(tester, _name), 'Quintal');
  }, variant: onWindows);
}
