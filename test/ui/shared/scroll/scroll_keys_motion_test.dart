import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump/pump_scroll_keys.dart';

const _down = LogicalKeyboardKey.arrowDown;

void main() {
  testWidgets('it takes 100 ms to arrive, as `ease` goes', (tester) async {
    final (:controller, answers: _) = await pumpScrollKeys(tester);

    await tester.sendKeyEvent(_down);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      controller.offset,
      moreOrLessEquals(40 * Curves.ease.transform(0.5), epsilon: 0.1),
    );

    await tester.pump(const Duration(milliseconds: 51));
    expect(controller.offset, 40);
  });

  testWidgets('a key on the way adds to where it was going', (tester) async {
    final (:controller, answers: _) = await pumpScrollKeys(tester);

    await tester.sendKeyEvent(_down);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    await pressAndRest(tester, _down);

    expect(controller.offset, 80);
  });

  testWidgets('a held key repeats', (tester) async {
    final (:controller, :answers) = await pumpScrollKeys(tester);

    await tester.sendKeyDownEvent(_down);
    await tester.sendKeyRepeatEvent(_down);
    await tester.sendKeyRepeatEvent(_down);
    await tester.sendKeyUpEvent(_down);
    await tester.pumpAndSettle();

    expect(controller.offset, 120);
    expect(answers, [true, true, true, false]);
  });

  testWidgets('what moved it on the way is where the next key starts', (
    tester,
  ) async {
    final (:controller, answers: _) = await pumpScrollKeys(tester);

    await tester.sendKeyEvent(_down);
    await tester.pump(const Duration(milliseconds: 30));
    controller.jumpTo(500);
    await tester.pump();
    await pressAndRest(tester, _down);

    expect(controller.offset, 540);
  });

  testWidgets('with motion reduced it is there at once', (tester) async {
    final (:controller, answers: _) = await pumpScrollKeys(
      tester,
      isReduced: true,
    );

    await tester.sendKeyEvent(_down);

    expect(controller.offset, 40);
  });

  testWidgets('it rests on a whole pixel', (tester) async {
    final (:controller, answers: _) = await pumpScrollKeys(
      tester,
      pixelRatio: 1.25,
    );

    await pressAndRest(tester, LogicalKeyboardKey.pageDown);

    // 175 px are 218.75 physical ones.
    expect(controller.offset * 1.25, moreOrLessEquals(219));
  });
}
