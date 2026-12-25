import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_filter_bar.dart';
import '../../../support/pump/pump_filter_list.dart';

void main() {
  testWidgets('a button with its list open stays lit with no mouse on it', (
    tester,
  ) async {
    final shown = await pumpFilterBar(tester);
    final colors = clayPalette(Tone.dark);
    final status = filterButton(FilterFacet.status);
    expect(groundOf(tester, status), isNull);
    expect(borderOf(tester, status), colors.line);

    shown.openFacet.value = (facet: FilterFacet.status, isByKeyboard: false);
    await tester.pumpAndSettle();

    expect(groundOf(tester, status), colors.bg1);
    expect(borderOf(tester, status), colors.line2);
  });

  testWidgets('arrow down on the button of a list that is already open goes '
      'into it again', (tester) async {
    final shown = await pumpFilterBar(tester);
    final category = filterButton(FilterFacet.category);
    await pressTab(tester);
    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
    // Back over the search and the other buttons, with the list open.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    for (var step = 0; step < 5; step++) {
      await pressAndSettle(tester, LogicalKeyboardKey.tab);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(hasFocus(tester, category), isTrue);
    expect(filterList, findsOneWidget);

    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);

    expect(hasFocus(tester, filterOption(0)), isTrue);
    expect(shown.asks, ['open category by keyboard']);
  });
}
