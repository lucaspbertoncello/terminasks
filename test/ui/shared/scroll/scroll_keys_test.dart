import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/scroll/scroll_keys.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

import '../../../support/pump/pump_scroll_keys.dart';

const _down = LogicalKeyboardKey.arrowDown;

void main() {
  testWidgets('an arrow walks 40 px, down and up', (tester) async {
    final (:controller, answers: _) = await pumpScrollKeys(tester);

    await pressAndRest(tester, _down);
    await pressAndRest(tester, _down);
    expect(controller.offset, 80);

    await pressAndRest(tester, LogicalKeyboardKey.arrowUp);
    expect(controller.offset, 40);
  });

  testWidgets('a page is 87.5% of what is seen', (tester) async {
    final (:controller, answers: _) = await pumpScrollKeys(tester);

    await pressAndRest(tester, LogicalKeyboardKey.pageDown);
    await pressAndRest(tester, LogicalKeyboardKey.pageDown);
    expect(controller.offset, 350);

    await pressAndRest(tester, LogicalKeyboardKey.pageUp);
    expect(controller.offset, 175);
  });

  testWidgets('End and Home go to the ends', (tester) async {
    final (:controller, answers: _) = await pumpScrollKeys(tester);

    await pressAndRest(tester, LogicalKeyboardKey.end);
    expect(controller.offset, 1800);

    await pressAndRest(tester, LogicalKeyboardKey.home);
    expect(controller.offset, 0);
  });

  testWidgets('at an end the key is used and nothing moves', (tester) async {
    final (:controller, :answers) = await pumpScrollKeys(tester);

    await pressAndRest(tester, LogicalKeyboardKey.arrowUp);

    expect(controller.offset, 0);
    expect(answers.first, isTrue);
  });

  testWidgets('Space is not taken unless it is asked', (tester) async {
    final (:controller, :answers) = await pumpScrollKeys(tester);

    await pressAndRest(tester, LogicalKeyboardKey.space);

    expect(controller.offset, 0);
    expect(answers.first, isFalse);
  });

  testWidgets('Space goes down a page, and up with Shift', (tester) async {
    final (:controller, answers: _) = await pumpScrollKeys(
      tester,
      takesSpace: true,
    );

    await pressAndRest(tester, LogicalKeyboardKey.space);
    await pressAndRest(tester, LogicalKeyboardKey.space);
    expect(controller.offset, 350);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await pressAndRest(tester, LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(controller.offset, 175);
  });

  testWidgets('with Shift, a key other than Space is left alone', (
    tester,
  ) async {
    final (:controller, :answers) = await pumpScrollKeys(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await pressAndRest(tester, _down);
    await pressAndRest(tester, LogicalKeyboardKey.pageDown);
    await pressAndRest(tester, LogicalKeyboardKey.end);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    expect(controller.offset, 0);
    expect(answers, everyElement(isFalse));
  });

  testWidgets('any other key is left alone', (tester) async {
    final (:controller, :answers) = await pumpScrollKeys(
      tester,
      takesSpace: true,
    );

    await pressAndRest(tester, LogicalKeyboardKey.arrowLeft);
    await pressAndRest(tester, LogicalKeyboardKey.keyJ);

    expect(controller.offset, 0);
    expect(answers, everyElement(isFalse));
  });

  test('with nothing to scroll, the key is not used', () {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    final isUsed = ScrollKeys(controller).handle(
      const KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.arrowDown,
        logicalKey: _down,
        timeStamp: Duration.zero,
      ),
      motion: const TerminalMotion(isReduced: false),
      isShift: false,
    );

    expect(isUsed, isFalse);
  });
}
