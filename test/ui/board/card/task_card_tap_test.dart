import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/click_on.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  late List<String> done;

  setUp(() => done = []);

  /// A card that writes down in [done] each whole click, and what edits it.
  Future<void> pumpCard(WidgetTester tester) {
    return pumpCards(tester, [
      testCard(
        sampleTask(),
        onTap: () => done.add('tap'),
        onEdit: () => done.add('edit'),
      ),
    ]);
  }

  for (final part in [null, 'title', 'due']) {
    testWidgets('a click on ${part ?? 'the card'} is told once, when the mouse '
        'goes up', (tester) async {
      await pumpCard(tester);

      final mouse = await tester.startGesture(
        tester.getCenter(cardPart('t1', part)),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(done, isEmpty);
      await mouse.up();

      expect(done, ['tap']);
    });
  }

  testWidgets('each of two clicks is told, before the card is edited', (
    tester,
  ) async {
    await pumpCard(tester);

    await clickOn(tester, cardPart('t1', 'title'));
    await clickOn(tester, cardPart('t1', 'title'));

    expect(done, ['tap', 'tap', 'edit']);
  });

  testWidgets('a finger that taps is told too', (tester) async {
    await pumpCard(tester);

    await tester.tap(cardPart('t1', 'title'), warnIfMissed: false);

    expect(done, ['tap']);
  });

  for (final part in ['box', 'move']) {
    testWidgets('a click on $part is not of the card', (tester) async {
      await pumpCard(tester);

      await clickOn(tester, cardPart('t1', part));

      expect(done, isEmpty);
    });
  }

  testWidgets('the other button of the mouse, and a press that is pulled '
      'away, are not clicks', (tester) async {
    await pumpCard(tester);

    await clickOn(tester, cardPart('t1', 'title'), buttons: kSecondaryButton);
    await tester.drag(
      cardPart('t1'),
      const Offset(0, 40),
      kind: PointerDeviceKind.mouse,
    );

    expect(done, isEmpty);
  });
}
