import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/cursor/drawn_cursor.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/motion/day_scene.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_cursor.dart';

const Duration _fade = Duration(milliseconds: 160);

void main() {
  testWidgets('while the day of before goes away, the cursor fades where it '
      'was, and not around a card that is still to come', (tester) async {
    final container = await pumpTwoDays(tester);
    final selection = container.read(selectedTaskProvider.notifier);
    selection.select('old0');
    await tester.pump();
    final place = borderAround(tester, 'old0');

    container.open(friday);
    await tester.pump();
    // The arrows already go through the cards of the new day.
    selection.select('new1');
    await tester.pump();
    await tester.pump(_fade * 0.5);

    expect(drawnCursor(tester)?.border, rectMoreOrLessEquals(place));
    expect(drawnCursor(tester)?.opacity, inExclusiveRange(0, 1));
    await tester.pump(dayInDelay - _fade * 0.5);
    await tester.pump();

    expect(
      drawnCursor(tester)?.border,
      rectMoreOrLessEquals(borderAround(tester, 'new1')),
    );
    expect(drawnCursor(tester)?.opacity, 1);
  });

  testWidgets('the cursor and the focus leave a card that flies to another '
      'day', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    await tester.tapAt(tester.getCenter(cardPart('t1')));
    await tester.pump();
    expect(container.selected, 't1');
    expect(hasFocus(tester, cardPart('t1')), isTrue);
    expect(drawnCursor(tester)?.opacity, 1);

    await depart(tester, container);
    await tester.pump(_fade);

    expect(flyingCopy('t1'), findsOneWidget);
    expect(drawnCursor(tester)?.opacity, 0);
    expect(hasFocus(tester, cardPart('t1')), isFalse);
  });

  testWidgets('nor do they go back to the card that had them before', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    await tester.tapAt(tester.getCenter(cardPart('t2')));
    await tester.pump();
    expect(hasFocus(tester, cardPart('t2')), isTrue);
    // A click would make Flutter forget who had the focus before; Tab does not.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await pressTab(tester);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(hasFocus(tester, cardPart('t1')), isTrue);
    expect(container.selected, 't1');

    await depart(tester, container);
    await tester.pump(dayFlight * 0.5);
    expect(hasFocus(tester, cardPart('t2')), isFalse);
    expect(container.selected, isNot('t2'));

    await tester.pump(wholeFlight);
    await tester.pump(wholeFlight);
    expect(cardPart('t1'), findsNothing);
    expect(hasFocus(tester, cardPart('t2')), isFalse);
    expect(container.selected, isNot('t2'));
  });

  testWidgets('a day that comes back brings the cursor of its task', (
    tester,
  ) async {
    final container = await pumpTwoDays(tester);
    container.read(selectedTaskProvider.notifier).select('old1');
    await tester.pump();

    container.open(friday);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    container.open(today);
    await tester.pump();
    await tester.pump(dayInDelay);

    expect(
      drawnCursor(tester)?.border,
      rectMoreOrLessEquals(borderAround(tester, 'old1')),
    );
    expect(drawnCursor(tester)?.opacity, 1);
  });
}
