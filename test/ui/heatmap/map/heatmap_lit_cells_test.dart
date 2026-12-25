import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/heatmap/cell_edges.dart';
import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_heatmap_map.dart';

final TerminalColors _colors = clayPalette(Tone.dark);
final TerminalTints _tints = TerminalTints(_colors, Tone.dark);

Heatmap _by(HeatUnit unit, {Day? openDay}) {
  return measuredHeatmap(
    openDay: openDay,
    choice: HeatChoice(unit: unit),
  );
}

Color _litOver(Color ground) => Color.alphaBlend(_tints.litCellLine, ground);

Color _shareOver(Color color, double share) {
  return Color.lerp(_colors.bg, color, share) ?? color;
}

void main() {
  late FocusNode focus;
  setUp(() => focus = FocusNode());
  tearDown(() => focus.dispose());

  Future<void> pump(WidgetTester tester, Heatmap heatmap) {
    return pumpHeatmapMap(tester, heatmap, gridFocusNode: focus);
  }

  Future<TestGesture> pumpWithMouseAt(
    WidgetTester tester,
    Heatmap heatmap,
    Day day,
  ) async {
    await pump(tester, heatmap);
    final mouse = await addMouse(tester);
    await mouse.moveTo(cellInWindow(tester, day).center);
    await tester.pump();
    return mouse;
  }

  testWidgets('the stretch of the day under the mouse is whole, with a line '
      'inside each day', (tester) async {
    final heatmap = _by(HeatUnit.week);
    await pumpWithMouseAt(tester, heatmap, Day(2026, 5, 13));
    await tester.pumpAndSettle();

    Color levelOf(Day day) => _tints.heatLevels[heatmap.levelOf(day)];
    // From Monday to Sunday.
    for (final day in [Day(2026, 5, 11), Day(2026, 5, 17)]) {
      final level = levelOf(day);
      await expectCell(tester, day, line: _litOver(level), ground: level);
    }
    for (final day in [Day(2026, 5, 6), Day(2026, 5, 18)]) {
      final half = _shareOver(levelOf(day), 0.5);
      await expectCell(tester, day, line: half, ground: half);
    }
  });

  testWidgets('the open day does not get the line', (tester) async {
    final heatmap = _by(HeatUnit.month, openDay: Day(2026, 12, 16));
    await pumpWithMouseAt(tester, heatmap, Day(2026, 12, 22));
    await tester.pumpAndSettle();

    final level = _tints.heatLevels[heatmap.levelOf(Day(2026, 12, 16))];
    await expectCell(tester, Day(2026, 12, 16), line: level, ground: level);
    final beside = _tints.heatLevels[heatmap.levelOf(Day(2026, 12, 15))];
    await expectCell(
      tester,
      Day(2026, 12, 15),
      line: _litOver(beside),
      ground: beside,
    );
  });

  testWidgets('in a day that has not come, the line takes the place of the '
      'outline, from one color to the other', (tester) async {
    final day = Day(2026, 12, 29);
    final lit = _litOver(_colors.bg);
    final mouse = await pumpWithMouseAt(tester, _by(HeatUnit.week), day);
    await expectCell(
      tester,
      day,
      line: _shareOver(_colors.line, 0.5),
      ground: _colors.bg,
    );

    await tester.pump(const Duration(milliseconds: 80));
    final color =
        Color.lerp(_colors.line, lit, Curves.ease.transform(0.5)) ?? lit;
    final share = 0.5 + Curves.ease.transform(80 / 250) / 2;
    final half = _shareOver(color, share);
    await expectCell(tester, day, line: half, ground: _colors.bg);

    // Where it was, when the mouse goes away.
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await expectCell(tester, day, line: half, ground: _colors.bg);

    await mouse.moveTo(cellInWindow(tester, day).center);
    await tester.pumpAndSettle();
    await expectCell(tester, day, line: lit, ground: _colors.bg);
  });

  testWidgets('with the whole year chosen, nothing is lit', (tester) async {
    final heatmap = _by(HeatUnit.year);
    await pump(tester, heatmap);
    final before = await capturePng(tester);

    await pumpWithMouseAt(tester, heatmap, Day(2026, 5, 13));
    await tester.pumpAndSettle();

    expect(heatmapTip, findsOne);
    expect(listEquals(await capturePng(tester), before), isTrue);
  });

  testWidgets('another open day leaves the one before in the first frame', (
    tester,
  ) async {
    final (before, after) = (Day(2026, 12, 16), Day(2026, 12, 17));
    await pump(tester, _by(HeatUnit.day, openDay: before));
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(textOfTip(tester), isNotNull);

    final heatmap = _by(HeatUnit.day, openDay: after);
    await pump(tester, heatmap);

    final levels = _tints.heatLevels;
    final half = _shareOver(levels[heatmap.levelOf(before)], 0.5);
    await expectCell(tester, before, line: half, ground: half);
    final whole = levels[heatmap.levelOf(after)];
    await expectCell(tester, after, line: whole, ground: whole);
  });

  testWidgets('another unit is lit in the first frame', (tester) async {
    final (open, other) = (Day(2026, 12, 16), Day(2026, 12, 17));
    await pump(tester, _by(HeatUnit.day, openDay: open));
    focus.requestFocus();
    await tester.pumpAndSettle();

    final heatmap = _by(HeatUnit.week, openDay: open);
    await pump(tester, heatmap);

    final level = _tints.heatLevels[heatmap.levelOf(other)];
    await expectCell(tester, other, line: _litOver(level), ground: level);
  });

  testWidgets('another year puts out what was under the mouse in the first '
      'frame', (tester) async {
    final next = _by(HeatUnit.month, openDay: Day(2027, 5, 13));
    await pump(tester, next);
    final alone = await capturePng(tester);

    await pumpWithMouseAt(tester, _by(HeatUnit.month), Day(2026, 7, 15));
    final unlit = await capturePng(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(listEquals(await capturePng(tester), unlit), isFalse);
    await pump(tester, next);

    expect(listEquals(await capturePng(tester), alone), isTrue);
  });
}
