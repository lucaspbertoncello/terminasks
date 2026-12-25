import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_filter_bar.dart';
import '../../../support/pump/pump_filter_list.dart';

void main() {
  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets('${key.debugName} chooses and keeps the list open, on the '
        'chosen option', (tester) async {
      final shown = await openByArrow(tester);
      await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);

      await pressAndSettle(tester, key);

      expect(shown.asks.last, 'toggle category cli');
      expect(filterList, findsOneWidget);
      expect(hasFocus(tester, filterOption(1)), isTrue);
    });
  }

  testWidgets('the mouse chooses and keeps the list open, with the focus on '
      'the chosen option', (tester) async {
    final shown = await pumpFilterBar(tester);
    await clickOn(tester, filterButton(FilterFacet.category));
    await tester.pumpAndSettle();

    await clickOn(tester, filterOption(5));
    await tester.pumpAndSettle();

    expect(shown.asks.last, 'toggle category pes');
    expect(filterList, findsOneWidget);
    expect(hasFocus(tester, filterOption(5)), isTrue);
    expect(find.text('[x]'), findsOneWidget);
  });

  testWidgets('the first option leaves nothing chosen in the facet', (
    tester,
  ) async {
    final shown = await pumpFilterBar(tester);
    await clickOn(tester, filterButton(FilterFacet.category));
    await tester.pumpAndSettle();
    await clickOn(tester, filterOption(5));
    await tester.pumpAndSettle();

    await clickOn(tester, filterOption(0));
    await tester.pumpAndSettle();

    expect(shown.asks.last, 'clear category');
    expect(shown.filter.value.chosen(FilterFacet.category), isEmpty);
    expect(hasFocus(tester, filterOption(0)), isTrue);
  });

  testWidgets('each option counts what it would bring as the choices are', (
    tester,
  ) async {
    await pumpFilterBar(tester);
    await clickOn(tester, filterButton(FilterFacet.category));
    await tester.pumpAndSettle();
    String countOf(int index) {
      final text = find.descendant(
        of: filterOption(index),
        matching: find.byType(Text),
      );
      return tester.widgetList<Text>(text).last.data!;
    }

    expect([countOf(1), countOf(5)], ['1', '5']);

    await clickOn(tester, filterButton(FilterFacet.status));
    await tester.pumpAndSettle();
    await clickOn(tester, filterOption(4));
    await tester.pumpAndSettle();
    await clickOn(tester, filterButton(FilterFacet.category));
    await tester.pumpAndSettle();

    expect([countOf(1), countOf(5)], ['0', '1']);
  });
}
