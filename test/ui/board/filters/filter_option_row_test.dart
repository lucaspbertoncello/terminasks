import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/tag/priority_tag.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/focus_ring.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_filter_bar.dart';

final colors = clayPalette(Tone.dark);

/// Shows the list of [facet], opened with no focus of its own.
Future<void> _open(
  WidgetTester tester,
  FilterFacet facet, {
  BoardFilter filter = BoardFilter.empty,
}) async {
  final shown = await pumpFilterBar(tester, filter: filter);
  shown.openFacet.value = (facet: facet, isByKeyboard: false);
  await tester.pumpAndSettle();
}

/// The style of [text] in the line [index] of the list.
TextStyle? _styleIn(WidgetTester tester, int index, String text) {
  final found = find.descendant(
    of: filterOption(index),
    matching: find.text(text),
  );
  return tester.renderObject<RenderParagraph>(found).text.style;
}

void main() {
  testWidgets('the one under the mouse has the ground and the letters of what '
      'is lit', (tester) async {
    await _open(tester, FilterFacet.shift);
    expect(groundOf(tester, filterOption(1)), isNull);
    expect(styleOf(tester, 'manhã')?.color, colors.fg2);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(filterOption(1)));
    await tester.pumpAndSettle();

    expect(groundOf(tester, filterOption(1)), colors.bg3);
    expect(styleOf(tester, 'manhã')?.color, colors.fg);
  });

  testWidgets('it lights up in 120 ms', (tester) async {
    await _open(tester, FilterFacet.shift);
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(filterOption(1)));
    await tester.pump();
    for (final wait in const [60, 50]) {
      await tester.pump(Duration(milliseconds: wait));
      final color = styleOf(tester, 'manhã')?.color;
      expect(color, isNot(anyOf(colors.fg2, colors.fg)));
    }
    await tester.pump(const Duration(milliseconds: 11));

    expect(groundOf(tester, filterOption(1)), colors.bg3);
    expect(styleOf(tester, 'manhã')?.color, colors.fg);
  });

  testWidgets('the one with the focus of the keyboard is lit, with no ring', (
    tester,
  ) async {
    final shown = await pumpFilterBar(tester);
    shown.openFacet.value = (facet: FilterFacet.shift, isByKeyboard: true);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(groundOf(tester, filterOption(0)), isNull);
    expect(groundOf(tester, filterOption(1)), colors.bg3);
    expect(focusRing, findsNothing);
  });

  testWidgets('a line of 1 px parts the option of all from the other ones', (
    tester,
  ) async {
    await _open(tester, FilterFacet.shift);
    final line = find.descendant(
      of: filterList,
      matching: find.byType(ColoredBox),
    );
    final place = tester.getRect(line);

    expect(tester.widget<ColoredBox>(line).color, colors.line);
    expect(place.height, 1);
    expect(place.top - tester.getRect(filterOption(0)).bottom, 4);
    expect(tester.getRect(filterOption(1)).top - place.bottom, 4);
  });

  testWidgets('a chosen one has its mark in the accent', (tester) async {
    await _open(
      tester,
      FilterFacet.shift,
      filter: BoardFilter.empty.toggled(FilterFacet.shift, 'morning'),
    );

    expect(_styleIn(tester, 1, '[x]')?.color, colors.accent);
    expect(_styleIn(tester, 1, 'manhã')?.color, colors.fg);
    expect(_styleIn(tester, 2, '[ ]')?.color, colors.fg3);
  });

  testWidgets('a priority is written as today, the low one in the color of '
      'its line', (tester) async {
    await _open(tester, FilterFacet.priority);

    // The low one is only text, and takes the color of its line.
    expect(find.byType(PriorityTag), findsNWidgets(3));
    expect(styleOf(tester, '!extreme')?.fontWeight, FontWeight.w700);
    expect(styleOf(tester, '!alta')?.color, colors.orange);
    expect(styleOf(tester, '!média')?.color, colors.yellow);
    expect(styleOf(tester, '!baixa')?.color, colors.fg2);
  });

  testWidgets('tells the screen reader its name, its count and whether it is '
      'chosen', (tester) async {
    await _open(
      tester,
      FilterFacet.category,
      filter: BoardFilter.empty.toggled(FilterFacet.category, 'pes'),
    );

    expect(
      tester.getSemantics(filterOption(5)),
      isSemantics(label: '+pessoal, 5', hasToggledState: true, isToggled: true),
    );
    expect(
      tester.getSemantics(filterOption(0)),
      isSemantics(label: 'todas', hasToggledState: true, isToggled: false),
    );
  });
}
