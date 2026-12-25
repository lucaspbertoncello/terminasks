import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/click_on.dart';
import '../../../support/pump/pump_cards.dart';

void main() {
  testWidgets('two clicks edit once, and a third does not', (tester) async {
    final done = <String>[];
    await pumpCards(tester, [recordingCard(done)]);
    Future<void> click() async {
      await clickOn(tester, cardPart('t1', 'title'));
      await tester.pump(const Duration(milliseconds: 100));
    }

    await click();
    expect(done, isNot(contains('edit')));
    await click();
    expect(done.where((what) => what == 'edit'), hasLength(1));
    await click();
    expect(done.where((what) => what == 'edit'), hasLength(1));
  });

  testWidgets('two slow clicks do not edit', (tester) async {
    final done = <String>[];
    await pumpCards(tester, [recordingCard(done)]);

    for (var click = 0; click < 2; click++) {
      await clickOn(tester, cardPart('t1', 'title'));
      await tester.pump(const Duration(milliseconds: 600));
    }

    expect(done, isNot(contains('edit')));
  });

  testWidgets('two quick clicks on different places of the card do not edit', (
    tester,
  ) async {
    final done = <String>[];
    await pumpCards(tester, [recordingCard(done)]);

    for (final part in ['title', 'due']) {
      await clickOn(tester, cardPart('t1', part));
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(done.toSet(), {'select'});
  });

  testWidgets('the other button of the mouse selects, and never edits', (
    tester,
  ) async {
    final done = <String>[];
    await pumpCards(tester, [recordingCard(done)]);

    for (var click = 0; click < 2; click++) {
      await clickOn(tester, cardPart('t1', 'title'), buttons: kSecondaryButton);
      await tester.pump();
    }

    expect(done.toSet(), {'select'});
  });

  for (final (part, action) in [('box', 'toggle'), ('move', 'move')]) {
    testWidgets('clicking on $part does its action at once, and twice is two '
        'actions', (tester) async {
      final done = <String>[];
      await pumpCards(tester, [recordingCard(done)]);
      List<String> actions() => [
        for (final what in done)
          if (what != 'select') what,
      ];

      await clickOn(tester, cardPart('t1', part));
      await tester.pump();
      expect(actions(), [action]);

      await clickOn(tester, cardPart('t1', part));
      await tester.pump();
      expect(actions(), [action, action]);
    });
  }
}
