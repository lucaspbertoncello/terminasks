import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heat_row.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/heatmap/detail/count_line.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/heatmap_state.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_and_compare.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pump/pump_heatmap_detail.dart';
import '../../../support/pump/pump_themed.dart';

const List<String> _states = [
  'heatmap',
  'heatmapNotebook',
  'heatmapLaptop',
  'heatmapMedium',
  'heatmapSmallest',
  'heatmapSmallestScrolled',
  'heatmapDay',
  'heatmapDayEmpty',
  'heatmapFullDay',
  'heatmapWeek',
  'heatmapFirstWeek',
  'heatmapYear',
  'heatmapHours',
  'heatmapRate',
  'heatmapTwoCategories',
  'heatmapThreeCategories',
  'heatmapLongNames',
  'heatmapEmpty',
  'heatmapDayNothing',
  'heatmapPastYear',
  'heatmapNextYear',
];

// The summary and everything in it, which the file has after it.
Set<String> _partsOfSummary(HeatmapState state) {
  final paths = state.look.parts.keys.toList();
  return paths.sublist(paths.indexOf('summary')).toSet();
}

// The bar of a lone `4` loses more ink than its foot: the file has the row of
// the bar, 2 px above the one of the letters. The name of its line, on the same
// row of letters, is compared, and so is the place of the count.
bool _isFootOfFour(HeatmapState state, String difference) {
  final path = difference.split(': ').first;
  final part = state.look.parts[path];
  final bar = part?.baseline;
  return path.endsWith('/count') &&
      part?.text == '4' &&
      bar != null &&
      difference == '$path: letters stand on row ${bar + 2}, not $bar';
}

// One line of a count alone, and the text of its [part] as it is laid out.
Future<RenderParagraph> _pumpCount(
  WidgetTester tester,
  String part, {
  String name = 'sem categoria',
}) async {
  final HeatRow row = (name: name, color: null, count: 3, sixteenths: 16);
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 300, child: CountLine(row: row)),
    ),
  );
  return tester.renderObject<RenderParagraph>(find.byKey(ValueKey(part)));
}

void main() {
  testWidgets('a name of 14 letters is whole', (tester) async {
    final name = await _pumpCount(tester, 'name', name: '+administração');

    expect(name.didExceedMaxLines, isFalse);
  });

  testWidgets('a name of more than 14 letters is cut with an ellipsis', (
    tester,
  ) async {
    final name = await _pumpCount(tester, 'name', name: '+administrações');

    expect(name.overflow, TextOverflow.ellipsis);
    expect(name.didExceedMaxLines, isTrue);
  });

  testWidgets('a number stands at the right of its room', (tester) async {
    final count = await _pumpCount(tester, 'count');

    final letters = count.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: 1),
    );

    expect(
      letters.single.right,
      moreOrLessEquals(count.size.width, epsilon: 0.01),
    );
  });

  for (final tone in Tone.values) {
    for (final name in _states) {
      testWidgets('$name is as today in the ${tone.name} tone', (tester) async {
        final state = heatmapState(name);

        final differences = await pumpAndCompare(
          tester,
          state.look,
          measuredDetail(state),
          at: 'summary',
          covers: _partsOfSummary(state),
          tone: tone,
          prepare: () async {
            if (state.scroll > 0) {
              detailScroll(tester).jumpTo(state.scroll);
              await tester.pump();
            }
          },
        );

        expect(
          differences.where((line) => !_isFootOfFour(state, line)),
          isEmpty,
        );
      });
    }

    testWidgets('the button under the mouse is as today in the ${tone.name} '
        'tone', (tester) async {
      // Only what is under the mouse was measured: the rest is as at rest.
      final rest = heatmapState('heatmap');
      final hover = TodayLook.read('heatmapHover', file: 'heatmap_look.json');
      await pumpMeasuredDetail(tester, rest, tone: tone);
      final mouse = await addMouse(tester);
      await mouse.moveTo(tester.getCenter(detailPart('openBoard')));
      await tester.pumpAndSettle();

      final differences = await lookDifferences(
        tester,
        hover,
        tone: tone,
        covers: {'openBoard', 'openBoard/key'}.contains,
      );

      expect(differences, isEmpty);
    });
  }
}
