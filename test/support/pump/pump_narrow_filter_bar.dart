import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/categories/category.dart';

import 'pump_filter_bar.dart';

/// Where the bar ends in the smallest window: 20 px before the view switcher.
const double narrowRoomEnd = besideLeft - 20;

/// A point of the line, over what is seen of the narrow bar.
const Offset onNarrowBar = Offset(400, 195);

/// Shows the bar in a window of 980 × 640, in the room that it has there beside
/// the view switcher, with two categories chosen: its end does not fit.
Future<ShownFilterBar> pumpNarrowFilterBar(
  WidgetTester tester, {
  List<Category>? categories,
  double pixelRatio = 1,
  Widget? beside,
}) {
  return pumpFilterBar(
    tester,
    filter: BoardFilter.empty
        .toggled(FilterFacet.category, 'cli')
        .toggled(FilterFacet.category, 'pes'),
    categories: categories,
    physicalSize: const Size(980, 640) * pixelRatio,
    pixelRatio: pixelRatio,
    roomEnd: narrowRoomEnd,
    beside: beside,
  );
}
