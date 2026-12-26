import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../clock/moved_clock.dart';
import '../motion/last_minute.dart';
import '../motion/reduce_motion.dart';
import '../oracle/oracle_categories.dart';
import '../oracle/oracle_heat_tasks.dart';
import '../oracle/oracle_heatmap.dart';
import '../pixels/capture_pixels.dart';
import '../pump/pump_heatmap_detail.dart';
import 'shown_heatmap.dart';

final Color _ink = clayPalette(Tone.dark).fg;

/// Shows the heatmap of the measured year at the last minute of its today, or
/// at the [start], with everything in its place.
Future<(ProviderContainer, MovedClock)> pumpBeforeMidnight(
  WidgetTester tester, {
  DateTime? start,
  HeatMeasure measure = HeatMeasure.done,
}) {
  final store = oracleHeatStore();
  reduceMotion(tester);
  return pumpLastMinute(
    tester,
    tasks: store.tasks,
    removed: store.removed,
    parts: store.parts,
    categories: oracleCategories(oracleHeatValue('categories')),
    start: start,
    view: AppView.heatmap,
    heatChoice: HeatChoice(measure: measure),
  );
}

/// Lets the clock get to [moment], in another day, and the app turn to it.
Future<void> turnTo(
  WidgetTester tester,
  MovedClock clock,
  DateTime moment,
) async {
  clock.reach(tester, moment);
  await settleTurn(tester);
}

/// Expects the brackets only around [open] and the mark of today only in
/// [marked], or in none, of all the days of [days].
Future<void> expectOpenAndToday(
  WidgetTester tester,
  List<Day> days, {
  required Day open,
  required Day? marked,
}) async {
  final photo = await capturePixels(tester);
  for (final day in days) {
    final cell = cellInWindow(tester, day);
    final (x, y) = (cell.center.dx.floor(), cell.center.dy.floor());
    final sides = [
      photo.at(cell.left.round() - 5, y),
      photo.at(cell.right.round() + 4, y),
    ];
    expect(sides.every((color) => color == _ink), day == open, reason: '$day');
    final mark = photo.at(x, cell.bottom.round() - 3);
    expect(mark == _ink, day == marked, reason: 'the mark on $day');
  }
}

/// The name of the stretch over the summary, without the dash before it.
String? titleOfDetail(WidgetTester tester) {
  final title = tester.widget<Text>(
    find.descendant(of: detailPart('title'), matching: find.byType(Text)).first,
  );
  return title.textSpan?.toPlainText().replaceFirst('─ ', '');
}

/// What the summary says of the number at [index].
String statOfDetail(WidgetTester tester, int index) {
  final texts = tester.widgetList<Text>(
    find.descendant(of: detailPart('stat:$index'), matching: find.byType(Text)),
  );
  return texts.map((text) => text.data).join(' ');
}
