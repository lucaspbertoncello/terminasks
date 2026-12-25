import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_filter_bar.dart';

void main() {
  testWidgets('with reduced motion, all that changes in the line is there at '
      'once', (tester) async {
    final shown = await pumpFilterBar(tester, isMotionReduced: true);
    final colors = clayPalette(Tone.dark);
    final category = filterButton(FilterFacet.category);
    final clear = filterPart('clearFilters');
    final arrow = find.descendant(
      of: category,
      matching: find.byType(TerminalGlyph),
    );
    final fade = find.descendant(
      of: clear,
      matching: find.byType(FadeTransition),
    );
    final closed = tester.getTopLeft(arrow);

    shown.openFacet.value = (facet: FilterFacet.category, isByKeyboard: false);
    shown.filter.value = BoardFilter.empty.withText('pia');
    await tester.pump();

    // Half a turn puts the corner of the arrow across from where it was.
    final turned = closed + tester.getSize(arrow).bottomRight(Offset.zero);
    expect(tester.getTopLeft(arrow), offsetMoreOrLessEquals(turned));
    expect(groundOf(tester, category), colors.bg1);
    expect(tester.widget<FadeTransition>(fade).opacity.value, 1);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(filterOption(1)));
    await tester.pump();
    expect(groundOf(tester, filterOption(1)), colors.bg3);
    expect(styleOf(tester, '+clientes')?.color, isNot(colors.fg2));
    expect(styleOf(tester, 'sem categoria')?.color, colors.fg2);

    await mouse.moveTo(tester.getCenter(filterOption(6)));
    await tester.pump();
    expect(styleOf(tester, 'sem categoria')?.color, colors.fg);

    await mouse.moveTo(tester.getCenter(clear));
    await tester.pump();
    expect(groundOf(tester, clear), colors.bg3);
    expect(styleOf(tester, 'resetar')?.color, colors.fg);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
