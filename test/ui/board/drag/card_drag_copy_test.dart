import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _second = Duration(seconds: 1);

/// Where the point that was [grabbed], from the corner of the card, is seen
/// now.
Offset _seenAt(WidgetTester tester, Offset grabbed) {
  return tester.renderObject<RenderBox>(draggedCopy).localToGlobal(grabbed);
}

/// How tilted the copy is, in degrees, clockwise.
double _tiltOf(WidgetTester tester) {
  final way =
      _seenAt(tester, const Offset(100, 0)) - _seenAt(tester, Offset.zero);
  return way.direction * 180 / pi;
}

void main() {
  testWidgets('the copy is 2% larger around its middle, and goes along with '
      'the mouse', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 2));
    final slot = slotOf(tester, 'task0');
    final press = tester.getCenter(cardPart('task0', 'title'));
    final mouse = await tester.startGesture(
      press,
      kind: PointerDeviceKind.mouse,
    );

    for (final way in const [Offset(40, 0), Offset(-60, 90)]) {
      await mouse.moveTo(press + way);
      await tester.pump();
      await tester.pump(_second);

      expect(
        tester.getRect(draggedCopy),
        rectMoreOrLessEquals(
          Rect.fromCenter(
            center: slot.center + way,
            width: slot.width * 1.02,
            height: slot.height * 1.02,
          ),
          epsilon: 0.01,
        ),
      );
    }
    await mouse.up();
    await settleDrop(tester);
  });

  testWidgets('it tilts to the side it goes, up to 5 degrees, and is straight '
      'again a little after it stops', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 2));
    final mouse = await tester.startGesture(
      tester.getCenter(cardPart('task0', 'title')),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(0, 6));
    await tester.pump();
    expect(_tiltOf(tester), closeTo(0, 1e-6));

    await mouse.moveBy(const Offset(50, 0));
    await tester.pump();
    expect(_tiltOf(tester), closeTo(0.12 * 20, 1e-6));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_tiltOf(tester), closeTo(0.12 * 20 * pow(0.86, 6), 0.01));
    await tester.pump(_second);
    expect(_tiltOf(tester), closeTo(0, 1e-6));
    // The card that came under the mouse also ends what it does.
    await tester.pump();
    await tester.pump(_second);
    expect(tester.hasRunningAnimations, isFalse);

    await mouse.moveBy(const Offset(-500, 0));
    await tester.pump();
    expect(_tiltOf(tester), closeTo(-5, 1e-6));
    await mouse.up();
    await settleDrop(tester);
  });

  for (final tone in Tone.values) {
    testWidgets('it takes 240 ms to look lifted, and 240 ms to look as before '
        'once it falls: ${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await pumpDay(
        tester,
        tasks: tasksInARow(TaskStatus.doing, 2),
        tone: tone,
      );
      Color? ground() => groundOf(tester, draggedCopy);

      final hand = await CardInHand.take(tester, 'task0');
      expect(ground(), colors.bg2);
      await tester.pump();
      await tester.pump(dragRoom * 0.5);
      expect(ground(), isNot(anyOf(colors.bg2, colors.bg3)));
      await tester.pump(dragRoom * 0.5 - const Duration(milliseconds: 10));
      expect(ground(), isNot(colors.bg3));
      await tester.pump(const Duration(milliseconds: 10));
      expect(ground(), colors.bg3);

      await hand.bringOver(TaskStatus.doing, 'task1', above: -20);
      await hand.drop();
      await tester.pump(dragRoom * 0.5);
      expect(ground(), isNot(anyOf(colors.bg2, colors.bg3)));
      await tester.pump(dragRoom * 0.5);
      expect(ground(), colors.bg2);
      await settleDrop(tester);
    });
  }

  testWidgets('with motion reduced it does not tilt', (tester) async {
    reduceMotion(tester);
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 2));
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringTo(
      tester.getCenter(cardPart('task0')) + const Offset(90, 0),
    );

    expect(_tiltOf(tester), closeTo(0, 1e-6));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('the mouse is a closed hand everywhere until the card is back, '
      'and finds what is under the copy', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 2));
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringTo(const Offset(960, 60));
    expect(cursor(), SystemMouseCursors.grabbing);
    await hand.bringOver(TaskStatus.doing, 'task1', above: 200);
    expect(cursor(), SystemMouseCursors.grabbing);
    final under = tester.hitTestOnBinding(tester.getCenter(draggedCopy));
    final copy = tester.renderObject(draggedCopy);
    expect(under.path.map((entry) => entry.target), isNot(contains(copy)));

    await hand.drop();
    await settleDrop(tester);
    expect(cursor(), isNot(SystemMouseCursors.grabbing));
  });
}
