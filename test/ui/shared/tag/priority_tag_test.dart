import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/shared/tag/priority_tag.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

final Finder _tag = find.byType(PriorityTag);
final _colors = clayPalette(Tone.dark);

void main() {
  for (final (priority, text, color) in [
    (TaskPriority.low, '!baixa', _colors.fg3),
    (TaskPriority.medium, '!média', _colors.yellow),
    (TaskPriority.high, '!alta', _colors.orange),
  ]) {
    for (final isDone in [false, true]) {
      testWidgets('$text is only text, in its color, '
          '${isDone ? 'also when done' : 'when open'}', (tester) async {
        await _pump(tester, PriorityTag(priority, isDone: isDone));

        expect(styleOf(tester, text)!.color, color);
        expect(styleOf(tester, text)!.fontWeight, FontWeight.w400);
        expect(
          find.descendant(of: _tag, matching: find.byType(DecoratedBox)),
          findsNothing,
        );
      });
    }
  }

  for (final (isDone, ground, ink) in [
    (false, _colors.hot, _colors.onHot),
    (true, _colors.fg3, _colors.bg2),
  ]) {
    testWidgets(
      '!extreme is a block, ${isDone ? 'grey when done' : 'hot when '
                'open'}',
      (tester) async {
        await _pump(tester, PriorityTag(TaskPriority.extreme, isDone: isDone));

        expect(groundOf(tester, _tag), ground);
        expect(styleOf(tester, '!extreme')!.color, ink);
        expect(styleOf(tester, '!extreme')!.fontWeight, FontWeight.w700);
      },
    );
  }

  for (final pixelRatio in [1.0, 1.25, 1.5]) {
    testWidgets('the block falls on whole pixels at $pixelRatio, with corners '
        'of 2', (tester) async {
      await _pump(
        tester,
        const PriorityTag(TaskPriority.extreme, isDone: false),
        pixelRatio: pixelRatio,
      );

      expectWholePixels([tester.getRect(_tag)], pixelRatio);
      final box = tester.widget<DecoratedBox>(
        find.descendant(of: _tag, matching: find.byType(DecoratedBox)),
      );
      expect(
        (box.decoration as BoxDecoration).borderRadius,
        BorderRadius.circular(2),
      );
    });
  }
}

Future<void> _pump(WidgetTester tester, Widget tag, {double pixelRatio = 1}) {
  return pumpThemed(
    tester,
    Align(alignment: Alignment.topLeft, child: tag),
    pixelRatio: pixelRatio,
  );
}
