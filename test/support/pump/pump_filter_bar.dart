import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_count_text.dart';
import 'package:terminasks/domain/board/filter_counts.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_ids.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/filters/filter_bar.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../look/today_scene.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// A bar of filters on the screen: what it shows, which a test may change, and
/// what it asked for, in order.
typedef ShownFilterBar = ({
  ValueNotifier<BoardFilter> filter,
  ValueNotifier<OpenFacet?> openFacet,
  FocusNode search,
  FocusNode categoryList,
  List<String> asks,
});

/// Where today's app has the bar, in a window of 1920.
const Offset filterBarCorner = Offset(16, 177);

/// Where the view switcher starts in the smallest window of today.
const double besideLeft = 790;

/// The list of options that is open.
final Finder filterList = filterPart('filterList');

/// The part of the bar with this [name], as `search` or `clearFilters`.
Finder filterPart(String name) => find.byKey(ValueKey(name));

/// The button of [facet].
Finder filterButton(FilterFacet facet) => filterPart('filter:${facet.code}');

/// The line [index] of the open list; 0 is the one of every option.
Finder filterOption(int index) => filterPart('option:$index');

/// What a test of the bar starts with.
ShownFilterBar newFilterBar({
  BoardFilter filter = BoardFilter.empty,
  OpenFacet? openFacet,
}) {
  final shown = (
    filter: ValueNotifier(filter),
    openFacet: ValueNotifier(openFacet),
    search: FocusNode(),
    categoryList: FocusNode(),
    asks: <String>[],
  );
  addTearDown(shown.filter.dispose);
  addTearDown(shown.openFacet.dispose);
  addTearDown(shown.search.dispose);
  addTearDown(shown.categoryList.dispose);
  return shown;
}

/// The bar of the day of [todayScene], which is answered as the providers of
/// the app answer it.
Widget testFilterBar(ShownFilterBar shown, {List<Category>? categories}) {
  final scene = todayScene();
  final all = categories ?? scene.categories;
  final tasks = [
    for (final task in scene.tasks)
      if (task.day == Day.of(scene.now)) task,
  ];
  return ListenableBuilder(
    listenable: Listenable.merge([shown.filter, shown.openFacet]),
    builder: (_, _) => _filterBar(shown, all, tasks),
  );
}

FilterBar _filterBar(
  ShownFilterBar shown,
  List<Category> categories,
  List<Task> tasks,
) {
  final (:filter, :openFacet, :search, :categoryList, :asks) = shown;
  final ids = categoryIds(categories);
  void change(String ask, BoardFilter next) {
    asks.add(ask);
    filter.value = next;
  }

  return FilterBar(
    filter: filter.value,
    categories: categories,
    counts: switch (openFacet.value) {
      null => const {},
      (:final facet, isByKeyboard: _) => filterCounts(
        tasks,
        filter.value,
        facet,
        categoryIds: ids,
      ),
    },
    count: filterCountText(
      shown: tasks
          .where((task) => filter.value.matches(task, categoryIds: ids))
          .length,
      total: tasks.length,
    ),
    openFacet: openFacet.value,
    onOpenFacet: (open) {
      final how = (open?.isByKeyboard ?? false) ? ' by keyboard' : '';
      asks.add(open == null ? 'close' : 'open ${open.facet.code}$how');
      openFacet.value = open;
    },
    onToggle: (facet, code) =>
        change('toggle ${facet.code} $code', filter.value.toggled(facet, code)),
    onClear: (facet) =>
        change('clear ${facet.code}', filter.value.cleared(facet)),
    onClearAll: () => change('clear all', BoardFilter.empty),
    onSearch: (text) => change('search $text', filter.value.withText(text)),
    onLeaveSearch: () => asks.add('leave search'),
    searchFocus: search,
    categoryListFocus: categoryList,
  );
}

/// Shows the bar where today's app has it, up to the right side of the window or
/// up to [roomEnd], over the ground of the app, ready to be captured. What is
/// [beside] it starts at [besideLeft], on the same line.
Future<ShownFilterBar> pumpFilterBar(
  WidgetTester tester, {
  BoardFilter filter = BoardFilter.empty,
  List<Category>? categories,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  bool isMotionReduced = false,
  double? roomEnd,
  Widget? beside,
}) async {
  final shown = newFilterBar(filter: filter);
  // A layout puts what it draws on whole pixels, and so does this place.
  double whole(double value) => (value * pixelRatio).round() / pixelRatio;
  await pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(Tone.dark).bg,
        child: Stack(
          children: [
            Positioned(
              left: whole(filterBarCorner.dx),
              top: whole(filterBarCorner.dy),
              right: roomEnd == null
                  ? 0
                  : physicalSize.width / pixelRatio - roomEnd,
              height: 36,
              child: testFilterBar(shown, categories: categories),
            ),
            if (beside != null)
              Positioned(
                left: whole(besideLeft),
                top: whole(filterBarCorner.dy),
                child: beside,
              ),
          ],
        ),
      ),
    ),
    physicalSize: physicalSize,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
  return shown;
}
