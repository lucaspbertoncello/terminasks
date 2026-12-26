import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/fakes/fake_day_turn.dart';
import '../../../support/motion/last_minute.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_cursor.dart';

void main() {
  testWidgets('while the day turns no card is taken, and after it one is', (
    tester,
  ) async {
    final container = await pumpCursor(
      tester,
      overrides: [dayTurningProvider.overrideWith(FakeDayTurn.new)],
    );

    final idle = await CardInHand.take(tester, 'task1');
    expect(isDragging(container), isFalse);
    await idle.release();
    await tester.pump();

    endDayTurn(container);
    final hand = await CardInHand.take(tester, 'task1');
    expect(isDragging(container), isTrue);
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('a card pressed before the day turns is not taken in the middle '
      'of it', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    final press = tester.getCenter(cardPart('done0', 'title'));
    final mouse = await tester.startGesture(
      press,
      kind: PointerDeviceKind.mouse,
    );

    await clock.pass(tester, midnight);
    expect(container.isTurning, isTrue);
    await mouse.moveTo(press + const Offset(20, 0));
    await tester.pump();

    expect(isDragging(container), isFalse);
    await mouse.up();
    await settleTurn(tester);
    await letNoticesLeave(tester);
  });
}
