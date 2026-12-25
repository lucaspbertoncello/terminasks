import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/card/task_facts.dart';
import 'package:terminasks/ui/shared/dashed_frame/dashed_frame.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/standing_tasks.dart';

final Finder _dashes = find.byType(DashedFrame);
final _colors = clayPalette(Tone.dark);

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);
    for (final (isHovered, pixelRatio, line, ground) in [
      (false, 1.0, colors.line, colors.bg),
      (false, 1.25, colors.line, colors.bg),
      (true, 1.0, colors.line2, colors.bg3),
      (true, 1.25, colors.line2, colors.bg3),
    ]) {
      testWidgets('it has a border of dashes, '
          '${isHovered ? 'lit up under the mouse' : 'and no ground'}: '
          '${tone.code}, at $pixelRatio', (tester) async {
        await pumpCards(
          tester,
          [testCard(skippedTask)],
          tone: tone,
          pixelRatio: pixelRatio,
        );
        if (isHovered) {
          await (await addMouse(tester)).moveTo(const Offset(200, 8));
          await tester.pumpAndSettle();
        }

        final photo = await capturePixels(tester);
        // Far from the round corners.
        final end = (424 * pixelRatio).floor();
        final edge = [for (var x = 10; x < end; x++) photo.at(x, 0)];
        bool isOf(Color color, Color other) => isCloseColor(color, other, 1);
        final lines = edge.where((color) => isOf(color, line)).length;
        final gaps = edge.where((color) => isOf(color, ground)).length;
        // Of each 5 pixels, 2 at least are whole in the dash and 1 in the gap.
        expect(lines, greaterThan(edge.length * 0.38));
        expect(gaps, greaterThan(edge.length * 0.15));
        // One pixel below the border there is only the ground.
        expect({for (var x = 10; x < end; x++) photo.at(x, 1)}, {ground});
        expect(photo.at(200, 8), ground);
      });
    }

    testWidgets('its ground comes and goes in its own color, with no darker '
        'one on the way: ${tone.code}', (tester) async {
      await pumpCards(tester, [testCard(skippedTask)], tone: tone);
      final card = tester.getRect(cardPart('t1'));
      final mouse = await addMouse(tester);

      for (final place in [
        card.center,
        card.bottomRight + const Offset(10, 10),
      ]) {
        await mouse.moveTo(place);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));

        final onTheWay = groundOf(tester, cardPart('t1'))!;
        expect(onTheWay.a, inExclusiveRange(0.1, 0.9));
        expect(onTheWay.withValues(alpha: 1), isSameColorAs(colors.bg3));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('its ground and its dashes light up in 140 ms', (tester) async {
    await pumpCards(tester, [testCard(skippedTask)]);
    expect(groundOf(tester, cardPart('t1'))!.a, 0);
    expect(tester.widget<DashedFrame>(_dashes).color, _colors.line);

    await (await addMouse(tester))
        .moveTo(tester.getCenter(cardPart('t1', 'title')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(groundOf(tester, cardPart('t1'))!.a, inExclusiveRange(0.1, 0.9));
    final onTheWay = tester.widget<DashedFrame>(_dashes).color;
    expect(onTheWay, isNot(_colors.line));
    expect(onTheWay, isNot(_colors.line2));

    await tester.pump(const Duration(milliseconds: 81));
    expect(groundOf(tester, cardPart('t1')), _colors.bg3);
    expect(tester.widget<DashedFrame>(_dashes).color, _colors.line2);
  });

  testWidgets('with reduced motion it lights up at once', (tester) async {
    await pumpCards(tester, [testCard(skippedTask)], isMotionReduced: true);

    await (await addMouse(tester))
        .moveTo(tester.getCenter(cardPart('t1', 'title')));
    await tester.pump();

    expect(groundOf(tester, cardPart('t1')), _colors.bg3);
    expect(tester.widget<DashedFrame>(_dashes).color, _colors.line2);
  });

  testWidgets('its corners are of 6, as those of the other cards', (
    tester,
  ) async {
    await pumpCards(tester, [testCard(skippedTask)]);

    expect(tester.widget<DashedFrame>(_dashes).radius, 6);
    final ground = tester.widget<DecoratedBox>(
      find
          .descendant(of: cardPart('t1'), matching: find.byType(DecoratedBox))
          .first,
    );
    expect(
      (ground.decoration as BoxDecoration).borderRadius,
      BorderRadius.circular(6),
    );
  });

  testWidgets('lifted, it looks like any other card', (tester) async {
    await pumpCards(tester, [testCard(skippedTask, isLifted: true)]);

    expect(_dashes, findsNothing);
    expect(groundOf(tester, cardPart('t1')), _colors.bg3);
    expect(borderOf(tester, cardPart('t1')), _colors.accent);
    expect(shadowsOf(tester, cardPart('t1')), hasLength(2));

    await pumpCards(tester, [testCard(skippedTask)]);
    expect(_dashes, findsOneWidget);
  });

  testWidgets('its facts take the room of the button', (tester) async {
    double endOf(Finder part) => tester.getRect(part).right;
    final (title, facts) = (cardPart('t1', 'title'), find.byType(TaskFacts));

    await pumpCards(tester, [testCard(openTask)]);
    expect(endOf(facts), lessThan(endOf(title)));

    await pumpCards(tester, [testCard(skippedTask)]);
    expect(endOf(facts), endOf(title));
  });

  testWidgets('an extreme that was skipped has no fuse', (tester) async {
    await pumpCards(tester, [
      testCard(skippedTask.copyWith(priority: TaskPriority.extreme)),
    ]);

    expect(cardPart('t1', 'priority'), findsOneWidget);
    expect(cardPart('t1', 'fuse'), findsNothing);
  });
}
