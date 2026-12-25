import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/pump/pump_heatmap_map.dart';

void main() {
  final heatmap = measuredHeatmap();

  /// What is read, in order.
  List<String> labels(WidgetTester tester) {
    return [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        if (node.label.isNotEmpty) node.label,
    ];
  }

  testWidgets('the twelve months are read by their whole name, and then the '
      'days in the order of the calendar', (tester) async {
    await pumpHeatmapMap(tester, heatmap);

    final read = labels(tester);
    final months = read.take(12).toList();
    expect(months.first, 'janeiro de 2026');
    expect(months.last, 'dezembro de 2026');
    // Nothing else: neither the days of the week nor the empty places.
    expect(read.skip(12).where((label) => label != 'Dias de 2026'), [
      for (var count = 0; count < 365; count++)
        heatmap.textOf(Day(2026, 1, 1).addDays(count)),
    ]);
  });

  testWidgets('the grid has the name of its year', (tester) async {
    await pumpHeatmapMap(tester, measuredHeatmap(openDay: Day(2027, 2, 10)));

    expect(find.semantics.byLabel('Dias de 2027'), findsOne);
  });

  testWidgets('each day is a button, and the open one is the chosen one', (
    tester,
  ) async {
    await pumpHeatmapMap(tester, heatmap);

    for (final (day, isOpen) in [
      (measuredToday, true),
      (Day(2026, 12, 23), false),
    ]) {
      expect(
        find.semantics.byLabel(heatmap.textOf(day)),
        isSemantics(isButton: true, hasSelectedState: true, isSelected: isOpen),
      );
    }
  });

  testWidgets('a day is where its cell is, also in another width', (
    tester,
  ) async {
    final day = Day(2026, 5, 13);
    for (final width in [1886.0, 946.0]) {
      await pumpHeatmapMap(tester, heatmap, width: width);

      final node = find.semantics
          .byLabel(heatmap.textOf(day))
          .evaluate()
          .single;
      final geometry = shownCells(tester).geometry;
      expect(
        node.rect.shift(geometry.grid.topLeft),
        geometry.cellOf(day),
        reason: '$width',
      );
    }
  });

  testWidgets('opening another day moves the choice', (tester) async {
    await pumpHeatmapMap(tester, heatmap);

    await pumpHeatmapMap(tester, measuredHeatmap(openDay: Day(2026, 12, 23)));

    expect(
      find.semantics.byLabel(heatmap.textOf(Day(2026, 12, 23))),
      isSemantics(isSelected: true),
    );
    expect(
      find.semantics.byLabel(heatmap.textOf(measuredToday)),
      isSemantics(isSelected: false),
    );
  });

  testWidgets('to act on a day does what a click on it does', (tester) async {
    final opened = <Day>[];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpHeatmapMap(
      tester,
      heatmap,
      onOpenDay: opened.add,
      gridFocusNode: focus,
    );

    tester.semantics.tap(
      find.semantics.byLabel(heatmap.textOf(Day(2026, 5, 13))),
    );
    await tester.pump();

    expect(opened, [Day(2026, 5, 13)]);
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('the focus is on the open day, and on no other', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpHeatmapMap(tester, heatmap, gridFocusNode: focus);
    final open = find.semantics.byLabel(heatmap.textOf(measuredToday));
    final other = find.semantics.byLabel(
      heatmap.textOf(measuredToday.addDays(-1)),
    );
    expect(open, isSemantics(isFocusable: true, isFocused: false));

    focus.requestFocus();
    await tester.pump();
    expect(open, isSemantics(isFocusable: true, isFocused: true));
    expect(other, isSemantics(isFocusable: false));
    expect(find.semantics.byFlag(SemanticsFlag.isFocused), findsOne);

    focus.unfocus();
    await tester.pump();
    expect(open, isSemantics(isFocusable: true, isFocused: false));
  });

  testWidgets('the tip is not read: the day already says it', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpHeatmapMap(tester, heatmap, gridFocusNode: focus);

    focus.requestFocus();
    await tester.pump();

    final text = heatmap.textOf(measuredToday);
    expect(textOfTip(tester), text);
    expect(find.semantics.byLabel(text), findsOne);
  });
}
