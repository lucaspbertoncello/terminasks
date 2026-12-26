import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/input/field_gestures.dart';
import '../../../../support/input/focus_ring.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_category_colors.dart';

void main() {
  testWidgets('a click gives the focus, without the ring of the keyboard, and '
      'a click elsewhere takes it', (tester) async {
    await pumpHealthColors(tester);

    await chooseColor(tester, 5);
    final focused = hasFocus(tester, healthColor(5));
    final rings = focusRing.evaluate().length;
    await tester.tapAt(Offset.zero, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect((focused, rings), (true, 0));
    expect(hasFocus(tester, healthColor(5)), isFalse);
  });

  testWidgets('the arrows go around the colors, from the first to the last', (
    tester,
  ) async {
    final log = await pumpHealthColors(tester);
    await chooseColor(tester, 0);
    log.clear();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();

    expect(log, ['recolor h pink']);
    expect(hasFocus(tester, healthColor(7)), isTrue);
  });

  testWidgets('the keyboard stops once on the colors, at the chosen one, with '
      'the ring 4 px away', (tester) async {
    await pumpHealthColors(tester);
    await focusField(tester, rowPart('h', 'name'));

    await pressTab(tester);
    await tester.pumpAndSettle();
    final atColor = hasFocus(tester, healthColor(2));
    final ring = await leftOfColor(tester, 2, 5);
    await pressTab(tester);

    expect(atColor, isTrue);
    expect(ring, clayPalette(Tone.dark).accent);
    expect(hasFocus(tester, rowPart('h', 'delete')), isTrue);
  });
}
