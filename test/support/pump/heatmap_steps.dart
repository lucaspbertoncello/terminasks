import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../input/add_mouse.dart';
import '../look/heatmap_state.dart';
import '../motion/reduce_motion.dart';
import '../oracle/oracle_heat_tasks.dart';
import 'heatmap_person.dart';
import 'pump_day.dart';
import 'pump_layers.dart';

/// The states whose choice was saved by the app of the day before. In the
/// others, the mouse makes it.
const Set<String> _savedBefore = {
  'heatmapDayNothing',
  'heatmapThreeCategories',
  'heatmapLongNames',
  'heatmapListChosen',
  'heatmapHoverFirst',
  'heatmapHoverSmallest',
};

/// The states in which the heatmap is as it opens, the ones of
/// [_savedBefore] too.
const Set<String> _asItOpens = {
  'heatmap',
  'heatmapNotebook',
  'heatmapLaptop',
  'heatmapMedium',
  'heatmapSmallest',
  'heatmapThreeCategories',
  'heatmapLongNames',
  'heatmapEmpty',
  'heatmapDayNothing',
  'heatmapHover',
};

/// What leads to each one of the others, up to where the mouse and the focus
/// are let go.
final Map<String, Future<void> Function(HeatmapPerson person)> _ways = {
  'heatmapSmallestScrolled': (person) => person.scrollToEnd(),
  'heatmapDay': (person) => person.choose('unit:day'),
  'heatmapDayEmpty': (person) async {
    await person.choose('unit:day');
    await person.press(LogicalKeyboardKey.arrowUp);
    await person.press(LogicalKeyboardKey.arrowLeft, 23);
  },
  'heatmapFullDay': (person) async {
    await person.choose('unit:day');
    await person.choose('measure:hours');
    await person.write('{', 10);
    await person.write(']');
  },
  'heatmapWeek': (person) => person.choose('unit:week'),
  'heatmapFirstWeek': (person) async {
    await person.choose('unit:week');
    await person.write('{', 51);
  },
  'heatmapYear': (person) => person.choose('unit:year'),
  'heatmapHours': (person) async {
    await person.choose('measure:hours');
    await person.openMonth('2026-05');
    await person.write('}');
    await person.write(']', 5);
  },
  'heatmapRate': (person) => person.choose('measure:rate'),
  'heatmapTwoCategories': (person) async {
    await person.choose('categories');
    await person.pick(const [3, 6]);
    await person.press(LogicalKeyboardKey.escape);
  },
  'heatmapPastYear': (person) => person.choose('previousYear'),
  'heatmapNextYear': (person) async {
    await person.write('l', 7);
    await person.write('k');
  },
};

/// What leads to the ones that were measured with the mouse or the focus on
/// something.
final Map<String, Future<void> Function(HeatmapPerson person)> _heldWays = {
  'heatmapList': (person) => person.choose('categories'),
  'heatmapListLongNames': (person) => person.choose('categories'),
  'heatmapListChosen': (person) async {
    await person.choose('categories');
    await person.press(LogicalKeyboardKey.arrowDown, 2);
  },
  'heatmapFocused': (person) => person.write('k'),
  'heatmapHoverCell': (person) => person.hover(Day(2026, 5, 13)),
  'heatmapHoverFuture': (person) => person.hover(Day(2026, 12, 31)),
  'heatmapHoverFirst': (person) => person.hover(Day(2026, 1, 1)),
  'heatmapHoverSmallest': (person) => person.hover(Day(2026, 12, 24)),
  'heatmapHoverYear': (person) async {
    await person.choose('unit:year');
    await person.hover(Day(2026, 5, 13));
  },
};

/// Shows the whole app, with the measured year in the database and less motion,
/// and takes it, by the keys and the mouse, from the board to where today's app
/// was when the state [name] of `heatmap_look.json` was measured, in its
/// window. Who asks for a [font] other than Geist Mono loads it first, with
/// `loadAppFonts`.
///
/// Gives the mouse, away from everything unless the state has it over
/// something. In `heatmapHover`, where it goes from part to part, that is for
/// who asked.
Future<TestGesture> pumpHeatmapState(
  WidgetTester tester,
  String name, {
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  double pixelRatio = 1,
}) async {
  final state = heatmapState(name);
  final store = oracleHeatStore();
  final isEmpty = state.heatmap.counts.isEmpty;
  reduceMotion(tester);
  await pumpDay(
    tester,
    tasks: isEmpty ? const [] : store.tasks,
    removed: isEmpty ? const {} : store.removed,
    parts: isEmpty ? const [] : store.parts,
    categories: state.categories,
    heatChoice: _savedBefore.contains(name)
        ? state.heatmap.choice
        : const HeatChoice(),
    tone: tone,
    font: font,
    physicalSize: state.window * pixelRatio,
    pixelRatio: pixelRatio,
  );
  final person = HeatmapPerson(tester, await addMouse(tester));
  // Backwards, the heatmap is the one next to the board.
  await person.write('V');
  await _follow(person, name);
  await settleLayer(tester);
  return person.mouse;
}

Future<void> _follow(HeatmapPerson person, String name) async {
  if (_heldWays[name] case final way?) {
    return way(person);
  }
  if (_ways[name] case final way?) {
    await way(person);
    return person.letGo();
  }
  if (!_asItOpens.contains(name)) {
    throw ArgumentError.value(name, 'name', 'Nothing leads to it');
  }
}
