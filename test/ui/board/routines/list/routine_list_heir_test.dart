import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/input/turn_wheel.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_routine_list.dart';

/// Three of the scene, in the order of the list: `bed`, `plants` and `trash`.
const List<String> _three = ['bed', 'plants', 'trash'];

final Finder _new = listPart('new');

/// Presses `parar` of the line [id] and then the one of its question.
Future<void> _stop(WidgetTester tester, String id) async {
  await clickPart(tester, routinePart(id, 'stop'));
  await clickPart(tester, routinePart(id, 'confirm'));
  await tester.pump(const Duration(milliseconds: 20));
  await tester.pumpAndSettle();
}

void main() {
  for (final isListLate in [false, true]) {
    final order = isListLate ? 'before' : 'after';
    testWidgets('stopped, with the answer $order the list, the focus goes to '
        'the `parar` of the next line, of the one before the last, and to the '
        'new one', (tester) async {
      await pumpLivingList(
        tester,
        routines: routinesOf(_three),
        isListLate: isListLate,
      );

      await _stop(tester, 'plants');
      expect(listPart('routine:plants'), findsNothing);
      expect(hasFocus(tester, routinePart('trash', 'stop')), isTrue);

      await _stop(tester, 'trash');
      expect(hasFocus(tester, routinePart('bed', 'stop')), isTrue);

      await _stop(tester, 'bed');
      expect(listPart('empty'), findsOne);
      expect(hasFocus(tester, _new), isTrue);
    }, variant: onWindows);
  }

  testWidgets('a stop that is refused closes the question and goes back to '
      '`parar`', (tester) async {
    await pumpLoggedList(tester, isAccepted: false);

    await clickPart(tester, routinePart('gym', 'stop'));
    await clickPart(tester, routinePart('gym', 'confirm'));

    expect(listPart('question'), findsNothing);
    expect(hasFocus(tester, routinePart('gym', 'stop')), isTrue);
  }, variant: onWindows);

  testWidgets('the question goes with a routine that leaves the list, and the '
      'focus to the next line', (tester) async {
    final list = await pumpLivingList(tester, routines: routinesOf(_three));
    await clickPart(tester, routinePart('plants', 'stop'));

    list.drop('plants');
    await tester.pumpAndSettle();

    expect(listPart('question'), findsNothing);
    expect(hasFocus(tester, routinePart('trash', 'stop')), isTrue);
  }, variant: onWindows);

  testWidgets('a line that leaves takes no focus from another', (tester) async {
    final list = await pumpLivingList(tester, routines: routinesOf(_three));
    await pressTab(tester);

    list.drop('plants');
    await tester.pumpAndSettle();

    expect(hasFocus(tester, routinePart('bed', 'edit')), isTrue);
  }, variant: onWindows);

  testWidgets('who the focus goes to is seen whole, also out of sight', (
    tester,
  ) async {
    final list = await pumpLivingList(
      tester,
      routines: sceneRoutines(),
      physicalSize: const Size(980, 360),
    );
    await pressTab(tester);
    await turnWheel(tester, tester.getCenter(routineBox), const Offset(0, 900));
    final box = tester.getRect(routineBox);
    expect(tester.getRect(routinePart('bed', 'stop')).top, lessThan(box.top));

    list.drop('walk');
    await tester.pumpAndSettle();

    expect(hasFocus(tester, routinePart('bed', 'stop')), isTrue);
    final stop = tester.getRect(routinePart('bed', 'stop'));
    expect(stop.top, greaterThanOrEqualTo(box.top));
    expect(stop.bottom, lessThanOrEqualTo(box.bottom));
  }, variant: onWindows);
}
