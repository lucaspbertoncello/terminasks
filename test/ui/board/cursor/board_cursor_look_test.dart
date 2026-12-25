import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/cursor/board_cursor.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/cursor/drawn_cursor.dart';
import '../../../support/cursor/framed_card.dart';
import '../../../support/input/click_on.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_board.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';

// Of the 255 of each channel: the ring is a color over another one.
const int _slack = 2;

void main() {
  for (final tone in Tone.values) {
    testWidgets('the cursor is the one of today, in ${tone.code}', (
      tester,
    ) async {
      final look = TodayLook.read('cursor');
      final part = look.parts['cursor']!;
      final container = await pumpBoard(tester, 'cursor', tone: tone);
      container.read(selectedTaskProvider.notifier).select('budget');
      await tester.pump();

      final photo = await capturePixels(tester);

      for (final (:side, :at, :dark, :light) in part.probes) {
        final color = tone == Tone.dark ? dark : light;
        expect(
          photo.at(at.dx.toInt(), at.dy.toInt()),
          color,
          reason: '$side at $at',
        );
      }
      final border = drawnCursor(tester)!.border;
      expect(border, rectMoreOrLessEquals(part.rect, epsilon: 1));
      expect(
        await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => path.startsWith('card:'),
        ),
        isEmpty,
      );
    }, variant: onWindows);

    testWidgets('around the border there are 3 px of ring, in ${tone.code}', (
      tester,
    ) async {
      final colors = clayPalette(tone);
      await _pumpSelected(tester, tone: tone);

      final row = await _rowAtLeft(tester, before: 5, after: 5);

      final ring = Color.alphaBlend(
        TerminalTints(colors, tone).cursorRing,
        colors.bg,
      );
      expect(row, [
        _isClose(colors.bg),
        for (var i = 0; i < 3; i++) _isClose(ring),
        _isClose(colors.accent),
        for (var i = 0; i < 3; i++) _isClose(colors.bg),
        _isClose(colors.line),
        _isClose(colors.bg2),
      ]);
    });
  }

  testWidgets('its corners have the radius of today, 6 px', (tester) async {
    await _pumpSelected(tester);

    expect(drawnCursor(tester)!.corner, const Radius.circular(6));
  });

  testWidgets('at 125% the ring is 3 whole pixels, the border is 1 and the gap '
      'is 4', (tester) async {
    final colors = clayPalette(Tone.dark);
    await _pumpSelected(tester, pixelRatio: 1.25);

    final row = await _rowAtLeft(tester, before: 5, after: 6, pixelRatio: 1.25);

    final ring = Color.alphaBlend(
      TerminalTints(colors, Tone.dark).cursorRing,
      colors.bg,
    );
    expect(row, [
      _isClose(colors.bg),
      for (var i = 0; i < 3; i++) _isClose(ring),
      _isClose(colors.accent),
      for (var i = 0; i < 4; i++) _isClose(colors.bg),
      _isClose(colors.line),
      _isClose(colors.bg2),
    ]);
  });

  testWidgets('the cursor lets the mouse reach the cards under it', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: [
        sampleTask(id: 'a'),
        sampleTask(id: 'b'),
      ],
    );
    for (final id in ['a', 'b']) {
      await clickOn(tester, cardPart(id));
      await tester.pump();

      expect(container.read(selectedTaskProvider), id);
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('the screen reader does not hear the cursor', (tester) async {
    final semantics = tester.ensureSemantics();
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    final root = tester.binding.renderViews.single.owner!.semanticsOwner!;
    String heard() => root.rootSemanticsNode!.toStringDeep();
    final before = heard();

    container.read(selectedTaskProvider.notifier).select('t1');
    await tester.pump();

    expect(drawnCursor(tester)?.opacity, 1);
    expect(find.byType(BoardCursor), findsOneWidget);
    expect(heard(), before);
    semantics.dispose();
  });
}

/// The app with a single card, which is selected.
Future<void> _pumpSelected(
  WidgetTester tester, {
  Tone tone = Tone.dark,
  double pixelRatio = 1,
}) async {
  final container = await pumpDay(
    tester,
    tasks: [sampleTask()],
    tone: tone,
    pixelRatio: pixelRatio,
  );
  container.read(selectedTaskProvider.notifier).select('t1');
  await tester.pump();
}

/// The physical pixels in the middle of the left side of the card, from
/// [before] of them outside the border of the cursor to [after] inside it.
Future<List<Color>> _rowAtLeft(
  WidgetTester tester, {
  required int before,
  required int after,
  double pixelRatio = 1,
}) async {
  final photo = await capturePixels(tester);
  final card = tester.getRect(cardPart('t1'));
  final left = ((card.left - cursorGap) * pixelRatio).round();
  final y = (card.center.dy * pixelRatio).round();
  return [
    for (var x = left - before + 1; x <= left + after; x++) photo.at(x, y),
  ];
}

Matcher _isClose(Color color) {
  return predicate<Color>(
    (found) => isCloseColor(found, color, _slack),
    'is close to ${colorCode(color)}',
  );
}
