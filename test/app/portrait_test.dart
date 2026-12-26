@Tags(['portrait'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/pixels/capture_pixels.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/agenda_steps.dart';
import '../support/pump/heatmap_steps.dart';
import '../support/pump/pump_board.dart';
import '../support/pump/pump_routines.dart';
import '../support/pump/pump_shell.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('draws the portrait of the app in ${tone.code}', (
      tester,
    ) async {
      await pumpShell(tester, tone: tone);

      await _savePortrait(tester, 'shell_${tone.code}');
    });
  }

  for (final (state, name, tone) in [
    ('board', 'board', Tone.dark),
    ('board', 'board', Tone.light),
    ('filters', 'filters', Tone.dark),
    ('boardSmallest', 'smallest', Tone.dark),
    ('formNew', 'form', Tone.dark),
    ('formNew', 'form', Tone.light),
    ('pickDay', 'pick_day', Tone.dark),
    ('pickStart', 'pick_start', Tone.dark),
    ('pickEnd', 'pick_end', Tone.dark),
    ('pickCategory', 'pick_category', Tone.dark),
    ('pickCategoryNew', 'pick_new_category', Tone.dark),
    ('calendar', 'calendar', Tone.dark),
    ('cursor', 'cursor', Tone.dark),
    ('help', 'help', Tone.dark),
    ('help', 'help', Tone.light),
    ('deleteQuestion', 'question', Tone.dark),
    ('dragging', 'drag', Tone.dark),
    ('dragging', 'drag', Tone.light),
  ]) {
    testWidgets('draws the portrait of the $name in ${tone.code}', (
      tester,
    ) async {
      await withShadows(() => pumpBoard(tester, state, tone: tone));

      await _savePortrait(tester, '${name}_${tone.code}');
    }, variant: onWindows);
  }

  for (final (state, name, tone) in [
    ('board', 'routines', Tone.dark),
    ('pastDay', 'past_day', Tone.dark),
    ('pastDay', 'past_day', Tone.light),
    ('form', 'routine_form', Tone.dark),
  ]) {
    testWidgets('draws the portrait of $name in ${tone.code}', (tester) async {
      await pumpRoutines(tester, state, tone: tone);

      await _savePortrait(tester, '${name}_${tone.code}');
    }, variant: onWindows);
  }

  for (final (state, name, tone) in [
    ('agenda', 'agenda', Tone.dark),
    ('agenda', 'agenda', Tone.light),
    ('agendaPastWeek', 'agenda_past_week', Tone.dark),
    ('agendaCrowded', 'agenda_crowded', Tone.dark),
    ('agendaMoving', 'agenda_moving', Tone.dark),
    ('agendaSmallest', 'agenda_smallest', Tone.dark),
  ]) {
    testWidgets('draws the portrait of $name in ${tone.code}', (tester) async {
      await withShadows(() async {
        await walkToAgendaState(tester, state, tone: tone);

        await _savePortrait(tester, '${name}_${tone.code}');
      });
    }, variant: onWindows);
  }

  for (final (state, name, tone) in [
    ('heatmap', 'heatmap', Tone.dark),
    ('heatmap', 'heatmap', Tone.light),
    ('heatmapDay', 'heatmap_day', Tone.dark),
    ('heatmapSmallest', 'heatmap_smallest', Tone.light),
    ('heatmapList', 'heatmap_list', Tone.dark),
    ('heatmapHoverCell', 'heatmap_hover', Tone.dark),
  ]) {
    testWidgets('draws the portrait of $name in ${tone.code}', (tester) async {
      await withShadows(() async {
        await pumpHeatmapState(tester, state, tone: tone);

        await _savePortrait(tester, '${name}_${tone.code}');
      });
    }, variant: onWindows);
  }
}

Future<void> _savePortrait(WidgetTester tester, String name) async {
  final portrait = await capturePng(tester);

  final file = File('build/portraits/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(portrait);
  expect(file.lengthSync(), greaterThan(0));
}
