import 'package:flutter_test/flutter_test.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_cursor.dart';

const Duration _hover = Duration(milliseconds: 700);

void main() {
  testWidgets('the mouse that stops on the button of another card with one in '
      'the hand opens no tooltip', (tester) async {
    await pumpCursor(tester);
    final tip = find.textContaining('mover para feito');
    // The frame goes below the next card, whose button is then there.
    final button = tester.getCenter(cardPart('task0', 'move'));
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringMouseTo(button);
    await tester.pump(dragRoom);
    await tester.pump(_hover);
    await tester.pump();

    final under = tester.getRect(cardPart('task1', 'move'));
    expect(under.contains(button), isTrue);
    expect(tip, findsNothing);
    await hand.drop();
    await settleDrop(tester);
  });
}
