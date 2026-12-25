import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/sample_task.dart';

final _colors = clayPalette(Tone.dark);

void main() {
  testWidgets('the fuse and its spark end above the border', (tester) async {
    await pumpCards(tester, [measuredCard('essay')]);

    // The card is 127 px high, and the tip is at 1 + 7 + 60% of 418.
    final photo = await capturePixels(tester);
    final spark = photo.column(260).sublist(122, 128);
    expect(spark, [
      _colors.bg2,
      _colors.spark,
      _colors.spark,
      _colors.spark,
      _colors.line,
      _colors.bg,
    ]);
    expect(photo.column(100).sublist(122, 128), [
      _colors.bg2,
      _colors.bg2,
      _colors.hot,
      _colors.hot,
      _colors.line,
      _colors.bg,
    ]);
    expect(photo.at(7, 125), _colors.bg2);
    expect(photo.at(8, 125), _colors.hot);
  });

  testWidgets('only an open extreme has a fuse', (tester) async {
    final extreme = sampleTask().copyWith(priority: TaskPriority.extreme);
    for (final (task, matcher) in [
      (extreme, findsOneWidget),
      (sampleTask(), findsNothing),
      (extreme.copyWith(status: TaskStatus.done), findsNothing),
    ]) {
      await pumpCards(tester, [testCard(task)]);

      expect(cardPart('t1', 'fuse'), matcher);
    }
  });

  testWidgets('a lifted card is as light as one under the mouse, with 2 px of '
      'the accent around it and a shadow below', (tester) async {
    Future<void> show({required bool isLifted}) {
      return pumpCards(tester, [
        const SizedBox(height: 40),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 60),
          child: testCard(sampleTask(), isLifted: isLifted),
        ),
      ]);
    }

    await withShadows(() async {
      await show(isLifted: false);
      await show(isLifted: true);
      await tester.pump(const Duration(milliseconds: 240));
    });

    expect(shadowsOf(tester, cardPart('t1')), [
      browserShadow(color: _colors.shadow, down: 18, blur: 40, spread: -14),
      BoxShadow(color: _colors.accent, spreadRadius: 1),
    ]);
    final card = tester.getRect(cardPart('t1'));
    final (x, y) = (card.center.dx.round(), card.top.round() + 5);
    final photo = await capturePixels(tester);
    expect(
      [for (var at = 0; at < 4; at++) photo.at(x, card.top.round() - 2 + at)],
      [isNot(_colors.accent), _colors.accent, _colors.accent, _colors.bg3],
    );
    expect(photo.at(card.left.round() - 1, y + 20), _colors.accent);
    expect(photo.at(card.right.round(), y + 20), _colors.accent);
    final below = card.bottom.round();
    expect(photo.at(x, below), _colors.accent);
    for (final (row, matcher) in [
      (below + 8, lessThan(_colors.bg.computeLuminance())),
      (below + 60, _colors.bg.computeLuminance()),
    ]) {
      expect(photo.at(x, row).computeLuminance(), matcher);
    }
  });

  testWidgets('the shadow and the line around a lifted card come from '
      'transparent, and go back to it', (tester) async {
    await pumpCards(tester, [testCard(sampleTask())]);
    final whole = [_colors.shadow.a, _colors.accent.a];
    for (final (isLifted, halfway, last) in [
      (true, Curves.ease.transform(0.5), 1.0),
      (false, 1 - Curves.ease.transform(0.5), 0.0),
    ]) {
      await pumpCards(tester, [testCard(sampleTask(), isLifted: isLifted)]);
      for (final seen in [halfway, last]) {
        await tester.pump(const Duration(milliseconds: 120));

        final shadows = shadowsOf(tester, cardPart('t1')) ?? const [];
        expect(
          [for (final shadow in shadows) shadow.color.a],
          [
            for (final alpha in whole)
              moreOrLessEquals(alpha * seen, epsilon: 0.01),
          ],
        );
      }
    }
  });

  testWidgets('a card takes 240 ms to be lifted, and as long to be put back', (
    tester,
  ) async {
    Color? ground() => groundOf(tester, cardPart('t1'));
    await pumpCards(tester, [testCard(sampleTask())]);
    for (final (isLifted, last) in [
      (true, _colors.bg3),
      (false, _colors.bg2),
    ]) {
      final first = ground();
      await pumpCards(tester, [testCard(sampleTask(), isLifted: isLifted)]);
      await tester.pump(const Duration(milliseconds: 120));
      final halfway = ground();
      expect(halfway, isNot(anyOf(first, last)));
      await tester.pump(const Duration(milliseconds: 110));
      expect(ground(), isNot(anyOf(halfway, last)));
      await tester.pump(const Duration(milliseconds: 10));
      expect(ground(), last);
      expect(
        borderOf(tester, cardPart('t1')),
        isLifted ? _colors.accent : _colors.line,
      );
    }
  });
}
