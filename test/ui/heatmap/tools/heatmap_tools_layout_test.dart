import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_tools_layout.dart';

import '../../../support/pump/pump_themed.dart';

// The year, the two groups of options, the category and the legend.
const List<Size> _measured = [
  Size(116, 28),
  Size(265.02, 26),
  Size(285.03, 26),
  Size(160.17, 28),
  Size(176.2, 20),
];

// Whole ones, which add up to 1122 with the gaps and the sides of one line.
const List<Size> _whole = [
  Size(116, 28),
  Size(265, 26),
  Size(285, 26),
  Size(160, 28),
  Size(176, 20),
];

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  List<Size> groups = _measured,
  bool isNarrow = false,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: HeatmapToolsLayout(
          isNarrow: isNarrow,
          children: [
            for (final (index, size) in groups.indexed)
              SizedBox.fromSize(key: ValueKey('group:$index'), size: size),
          ],
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

List<Offset> _places(WidgetTester tester, {int groups = 5}) {
  return [
    for (var index = 0; index < groups; index++)
      tester.getTopLeft(find.byKey(ValueKey('group:$index'))),
  ];
}

double _height(WidgetTester tester) {
  return tester.getSize(find.byType(HeatmapToolsLayout)).height;
}

void main() {
  testWidgets('in one line, 24 px apart, each in the middle of 39 px, and the '
      'last one at the right side', (tester) async {
    await _pump(tester, width: 1886);

    expect(_height(tester), 39);
    expect(_places(tester), const [
      Offset(12, 6),
      Offset(152, 7),
      Offset(441, 7),
      Offset(750, 6),
      Offset(1698, 10),
    ]);
  });

  testWidgets('the widths add up as they are, and only each place goes to a '
      'whole pixel', (tester) async {
    await _pump(
      tester,
      width: 600,
      groups: List.filled(5, const Size(10.4, 20)),
    );

    // 12, 46.4, 80.8 and 115.2: rounded one by one they would be 12, 46, 80.
    expect(
      [for (final place in _places(tester)) place.dx],
      [12, 46, 81, 115, 578],
    );
  });

  testWidgets('a narrow window has 8 px above and below, and 20 between, also '
      'when all fit', (tester) async {
    await _pump(tester, width: 1886, isNarrow: true);

    expect(_height(tester), 44);
    expect(_places(tester), const [
      Offset(12, 8),
      Offset(148, 9),
      Offset(433, 9),
      Offset(738, 8),
      Offset(1698, 12),
    ]);
  });

  testWidgets('what does not fit goes to a line below, 10 px after, and the '
      'last one stays at the right', (tester) async {
    await _pump(tester, width: 1086);

    // With the line below the bar, 75 px.
    expect(_height(tester), 74);
    expect(_places(tester), const [
      Offset(12, 8),
      Offset(148, 9),
      Offset(433, 9),
      Offset(738, 8),
      Offset(898, 46),
    ]);
  });

  testWidgets('a group that would end in the 12 px at the right side goes to '
      'the line below', (tester) async {
    // The category would end at 898, inside the bar.
    await _pump(tester, width: 905);

    expect(_places(tester), const [
      Offset(12, 8),
      Offset(148, 9),
      Offset(433, 9),
      Offset(12, 46),
      Offset(717, 50),
    ]);
  });

  testWidgets('each line is as high as what it has, and each group is in the '
      'middle of it', (tester) async {
    await _pump(tester, width: 600);

    expect(_height(tester), 8 + 28 + 10 + 28 + 10 + 20 + 8);
    expect(_places(tester), const [
      Offset(12, 8),
      Offset(148, 9),
      Offset(12, 47),
      Offset(317, 46),
      Offset(412, 84),
    ]);
  });

  testWidgets('it is one line while the five fit with 24 px between them', (
    tester,
  ) async {
    await _pump(tester, width: 1122, groups: _whole);
    expect(_height(tester), 39);

    // With 20 between them they are still in one, with the margins of a bar
    // that breaks.
    await _pump(tester, width: 1121, groups: _whole);
    expect(_height(tester), 44);
  });

  testWidgets('every place is on a whole physical pixel', (tester) async {
    await _pump(tester, width: 1086, pixelRatio: 1.25);

    for (final place in _places(tester)) {
      expect(
        place.dx * 1.25,
        moreOrLessEquals((place.dx * 1.25).roundToDouble()),
      );
      expect(
        place.dy * 1.25,
        moreOrLessEquals((place.dy * 1.25).roundToDouble()),
      );
    }
  });
}
