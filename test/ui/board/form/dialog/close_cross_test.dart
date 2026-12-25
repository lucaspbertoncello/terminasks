import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/glyph/glyph_painter.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/pixels/ground_of.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

void main() {
  testWidgets('under the mouse the cross and its ground change in 160 ms', (
    tester,
  ) async {
    await pumpTaskForm(tester);
    final colors = clayPalette(Tone.dark);
    final cross = formPart('close');
    expect(_inkOf(tester, cross), colors.fg3);

    await (await addMouse(tester)).moveTo(tester.getCenter(cross));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(groundOf(tester, cross), isNot(colors.bg3));
    expect(_inkOf(tester, cross), isNot(anyOf(colors.fg3, colors.fg)));

    await tester.pump(const Duration(milliseconds: 11));
    expect(groundOf(tester, cross), colors.bg3);
    expect(_inkOf(tester, cross), colors.fg);
  }, variant: onWindows);
}

Color _inkOf(WidgetTester tester, Finder cross) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: cross,
      matching: find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is GlyphPainter,
      ),
    ),
  );
  return (paint.painter! as GlyphPainter).color;
}
