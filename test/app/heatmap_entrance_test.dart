import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/columns/board_columns_view.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_entrance.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

import '../support/heatmap/coming_days.dart';
import '../support/heatmap/shown_heatmap.dart';
import '../support/motion/reduce_motion.dart';
import '../support/motion/seen_through_fades.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_heatmap.dart';

const Duration _last = Duration(milliseconds: 10);
const Curve _glide = Cubic(0.16, 1, 0.3, 1);

/// Where the heatmap has its box.
const Rect _place = Rect.fromLTWH(16, 229, 1888, 801);

Future<void> _show(WidgetTester tester, AppView view) async {
  tester.container().read(viewActionsProvider).show(view);
  await waitForDatabase(tester);
}

/// Expects [box] to be [way] of its way up to the place that has its top at
/// [top].
void _expectOnTheWay(WidgetTester tester, Finder box, double way, double top) {
  final seen = _glide.transform(way);
  expect(tester.getRect(box).top, closeTo(top + 8 * (1 - seen), 0.001));
  expect(seenThroughFades(tester, box), closeTo(seen, 0.001));
}

void main() {
  HeatmapEntrance daysOf(WidgetTester tester) {
    return shownCells(tester).motion.entrance;
  }

  testWidgets('the app that opens on the heatmap has the box in its place, and '
      'only the days come in', (tester) async {
    await pumpDay(tester, overrides: [opensOnHeatmap]);

    expect(tester.getRect(heatmapBox), _place);
    // Not even whole: an opacity costs a layer.
    expect(
      find.ancestor(of: heatmapBox, matching: find.byType(FadeTransition)),
      findsNothing,
    );
    expect(find.byType(BoardColumnsView), findsNothing);
    expect(daysOf(tester).at(0), 0);
    await tester.pump(const Duration(milliseconds: 250));
    expect(daysOf(tester).at(0), closeTo(arrivedAfter(250), 0.001));
    expect(tester.getRect(heatmapBox), _place);
    await tester.pumpAndSettle();
  });

  for (final from in [AppView.board, AppView.agenda]) {
    testWidgets('the heatmap that takes the place of the ${from.name} comes '
        'from 8 px below, in 300 ms, with its days', (tester) async {
      await pumpDay(tester);
      await _show(tester, from);
      await tester.pumpAndSettle();
      expect(heatmapBox, findsNothing);

      await _show(tester, AppView.heatmap);
      _expectOnTheWay(tester, heatmapBox, 0, _place.top);
      expect(daysOf(tester).at(0), 0);

      await tester.pump(const Duration(milliseconds: 150));
      _expectOnTheWay(tester, heatmapBox, 0.5, _place.top);
      expect(daysOf(tester).at(0), closeTo(arrivedAfter(150), 0.001));

      await tester.pump(const Duration(milliseconds: 150) - _last);
      expect(seenThroughFades(tester, heatmapBox), lessThan(1));

      await tester.pump(_last);
      _expectOnTheWay(tester, heatmapBox, 1, _place.top);
      expect(daysOf(tester).isOver, isFalse);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('the agenda that takes the place of the heatmap comes in '
      'too', (tester) async {
    await pumpDay(tester, overrides: [opensOnHeatmap]);
    await tester.pumpAndSettle();
    await _show(tester, AppView.board);
    await _show(tester, AppView.heatmap);
    await tester.pumpAndSettle();

    await _show(tester, AppView.agenda);

    expect(heatmapBox, findsNothing);
    _expectOnTheWay(tester, agendaPane, 0, 233);
    await tester.pumpAndSettle();
    _expectOnTheWay(tester, agendaPane, 1, 233);
  });

  testWidgets('without motion it is all there in the next frame', (
    tester,
  ) async {
    reduceMotion(tester);
    await pumpDay(tester);

    await _show(tester, AppView.heatmap);

    _expectOnTheWay(tester, heatmapBox, 1, _place.top);
    expect(daysOf(tester).isOver, isTrue);
    await tester.pumpAndSettle();
  });
}
