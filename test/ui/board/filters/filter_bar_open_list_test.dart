import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';

import '../../../support/pump/pump_filter_bar.dart';

void main() {
  testWidgets('taking the filters away also closes the open list', (
    tester,
  ) async {
    final shown = await pumpFilterBar(
      tester,
      filter: BoardFilter.empty.toggled(FilterFacet.category, 'cli'),
    );
    shown.openFacet.value = (facet: FilterFacet.status, isByKeyboard: false);
    await tester.pumpAndSettle();

    // As a screen reader does it, with no press that would close the list.
    tester.semantics.tap(find.semantics.byLabel('resetar'));
    await tester.pumpAndSettle();

    expect(shown.asks, ['close', 'clear all']);
    expect(filterList, findsNothing);
  });

  testWidgets('asks for the counts of the open list only', (tester) async {
    final shown = await pumpFilterBar(tester);
    expect(shown.counted, isEmpty);

    shown.openFacet.value = (facet: FilterFacet.shift, isByKeyboard: false);
    await tester.pumpAndSettle();

    expect(shown.counted, {FilterFacet.shift});
  });

  testWidgets('tells the screen reader the name of the line and of the list, '
      'apart from what they hold', (tester) async {
    final shown = await pumpFilterBar(tester);
    shown.openFacet.value = (facet: FilterFacet.shift, isByKeyboard: false);
    await tester.pumpAndSettle();

    expect(find.semantics.byLabel('filtros'), findsOne);
    expect(find.semantics.byLabel('turno'), findsOne);
  });
}
