import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';

import '../../../../support/input/field_gestures.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_character.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_panel.dart';
import '../../../../support/pump/pump_routine_list.dart';

/// Three of the scene, in the order of the list: `bed`, `plants` and `trash`.
const List<String> _three = ['bed', 'plants', 'trash'];

final Finder _new = listPart('new');

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('it opens on the box, and Tab goes to the first `editar`', (
    tester,
  ) async {
    await pumpLoggedList(tester);
    final focused = FocusManager.instance.primaryFocus;
    expect(focused, isNot(isA<FocusScopeNode>()));
    expect(hasFocus(tester, routinePart('walk', 'edit')), isFalse);

    await pressTab(tester);

    expect(hasFocus(tester, routinePart('walk', 'edit')), isTrue);
  }, variant: onWindows);

  testWidgets('Tab goes around: `editar` and `parar` of each line, or the two '
      'of the question, and then `+ nova tarefa fixa`', (tester) async {
    await pumpLoggedList(tester, routines: routinesOf(_three));
    await clickPart(tester, routinePart('bed', 'stop'));

    for (final place in [
      routinePart('plants', 'edit'),
      routinePart('plants', 'stop'),
      routinePart('trash', 'edit'),
      routinePart('trash', 'stop'),
      _new,
      routinePart('bed', 'confirm'),
      routinePart('bed', 'keep'),
    ]) {
      await pressTab(tester);
      expect(hasFocus(tester, place), isTrue, reason: '$place');
    }
  }, variant: onWindows);

  testWidgets('`parar` goes to `manter`, and the question of another line '
      'takes its place', (tester) async {
    final log = await pumpLoggedList(tester);

    await clickPart(tester, routinePart('bed', 'stop'));
    final asked = hasFocus(tester, routinePart('bed', 'keep'));
    await clickPart(tester, routinePart('gym', 'stop'));

    expect(asked, isTrue);
    expect(listPart('question'), findsOne);
    expect(routinePart('gym', 'question'), findsOne);
    expect(routinePart('gym', 'edit'), findsNothing);
    expect(hasFocus(tester, routinePart('gym', 'keep')), isTrue);
    expect(log, ['ask', 'ask']);
  }, variant: onWindows);

  testWidgets('`manter` goes back to the `parar` of its line', (tester) async {
    final log = await pumpLoggedList(tester);
    await clickPart(tester, routinePart('gym', 'stop'));

    await _press(tester, LogicalKeyboardKey.enter);

    expect(listPart('question'), findsNothing);
    expect(hasFocus(tester, routinePart('gym', 'stop')), isTrue);
    expect(log, ['ask', 'keep']);
  }, variant: onWindows);

  testWidgets('Esc with the question cancels it alone, without a word, and '
      'goes on to who is around without one', (tester) async {
    final passed = <LogicalKeyboardKey>[];
    final log = <String>[];
    await pumpPanel(
      tester,
      HearKeys(
        onKey: (event) {
          if (event is KeyDownEvent) {
            passed.add(event.logicalKey);
          }
          return KeyEventResult.ignored;
        },
        child: loggedRoutineList(sceneRoutines(), log: log),
      ),
    );
    await clickPart(tester, routinePart('gym', 'stop'));

    await _press(tester, LogicalKeyboardKey.escape);

    expect(listPart('question'), findsNothing);
    expect(hasFocus(tester, routinePart('gym', 'stop')), isTrue);
    expect(log, ['ask']);
    expect(passed, isEmpty);

    await _press(tester, LogicalKeyboardKey.escape);
    expect(passed, [LogicalKeyboardKey.escape]);
  }, variant: onWindows);

  testWidgets('`s` confirms nothing', (tester) async {
    final log = await pumpLoggedList(tester);
    await clickPart(tester, routinePart('gym', 'stop'));

    await pressCharacter(tester, 's');
    await tester.pumpAndSettle();

    expect(routinePart('gym', 'question'), findsOne);
    expect(log, ['ask']);
  }, variant: onWindows);
}
