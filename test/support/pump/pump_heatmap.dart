import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/heatmap/heatmap_view.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_map.dart';
import 'package:terminasks/ui/heatmap/tools/heatmap_tools.dart';
import 'package:terminasks/ui/shell/window_frame.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../heatmap/shown_heatmap.dart';
import '../input/click_on.dart';
import '../sound/play_nothing.dart';
import 'pump_day.dart';

// What the app has above and below its views, with the bar at the top apart.
const EdgeInsets _aroundView = EdgeInsets.only(top: 172, bottom: 34);

/// Has the app open on the heatmap.
final Override opensOnHeatmap = initialViewProvider.overrideWithValue(
  AppView.heatmap,
);

/// The box of the heatmap.
final Finder heatmapBox = find.byKey(const ValueKey('heatmap'));

/// Shows the heatmap where the app has its views, on the day of the clock of
/// [pumpDay], over a database that has [tasks], some of them [removed] from
/// their day, and the routines that have [parts], and waits for it. It opens
/// with [choice].
///
/// Gives the providers of the app.
Future<ProviderContainer> pumpHeatmap(
  WidgetTester tester, {
  List<Task> tasks = const [],
  List<RoutinePart> parts = const [],
  Set<String> removed = const {},
  List<Category>? categories,
  HeatChoice choice = const HeatChoice(),
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  SoundPlayer playSound = playNothing,
  List<Override> overrides = const [],
}) {
  return pumpDay(
    tester,
    tasks: tasks,
    parts: parts,
    removed: removed,
    categories: categories,
    tone: tone,
    physicalSize: physicalSize,
    playSound: playSound,
    heatChoice: choice,
    home: const WindowFrame(
      body: Padding(padding: _aroundView, child: HeatmapView()),
    ),
    overrides: overrides,
  );
}

/// The map on the screen, or null while there is only the bar.
Heatmap? heatmapOnScreen(WidgetTester tester) {
  final maps = tester.widgetList<HeatmapMap>(find.byType(HeatmapMap));
  return maps.singleOrNull?.heatmap;
}

/// The bar on the screen.
HeatmapTools toolsOnScreen(WidgetTester tester) {
  return tester.widget<HeatmapTools>(find.byType(HeatmapTools));
}

/// Clicks with the mouse on [part] of the heatmap, and waits for the database.
Future<void> clickInHeatmap(WidgetTester tester, Finder part) async {
  await clickOn(tester, part);
  await waitForDatabase(tester);
}

/// Clicks with the mouse on the cell of [day], and waits for the database.
Future<void> clickOnDay(WidgetTester tester, Day day) async {
  await tester.tapAt(
    cellInWindow(tester, day).center,
    kind: PointerDeviceKind.mouse,
  );
  await waitForDatabase(tester);
}
