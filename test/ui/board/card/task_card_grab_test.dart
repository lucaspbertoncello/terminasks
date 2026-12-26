import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/click_on.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/sample_task.dart';

/// Shows a card that writes down where it was grabbed and what it was asked.
Future<({List<Offset> grabs, List<String> done})> _pumpCard(
  WidgetTester tester,
) async {
  final grabs = <Offset>[];
  final done = <String>[];
  await pumpCards(tester, [
    testCard(
      sampleTask(),
      onGrab: (press) => grabs.add(press.position),
      onEdit: () => done.add('edit'),
    ),
  ]);
  return (grabs: grabs, done: done);
}

void main() {
  for (final part in ['title', 'due']) {
    testWidgets('a press on $part grabs the card', (tester) async {
      final (:grabs, done: _) = await _pumpCard(tester);

      await clickOn(tester, cardPart('t1', part));

      expect(grabs, [tester.getCenter(cardPart('t1', part))]);
    });
  }

  for (final part in ['box', 'move']) {
    testWidgets('a press on $part does not grab the card, and the next one '
        'beside it does', (tester) async {
      final (:grabs, done: _) = await _pumpCard(tester);

      await clickOn(tester, cardPart('t1', part));
      expect(grabs, isEmpty);

      await clickOn(tester, cardPart('t1', 'title'));
      expect(grabs, hasLength(1));
    });
  }

  testWidgets('a press that something else took is not the first of two '
      'clicks', (tester) async {
    final (grabs: _, :done) = await _pumpCard(tester);
    final place = tester.getCenter(cardPart('t1', 'title'));
    final mouse = await tester.startGesture(
      place,
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(40, 0));
    await mouse.moveTo(place);
    await mouse.up();
    await tester.pump(const Duration(milliseconds: 100));

    await clickOn(tester, cardPart('t1', 'title'));

    expect(done, isEmpty);
  });
}
