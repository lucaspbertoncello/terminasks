import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/click_on.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_heatmap_tools.dart';

void main() {
  testWidgets('the arrows of the year ask for one year back or forth', (
    tester,
  ) async {
    final shown = await pumpHeatmapTools(tester);

    await clickOn(tester, toolsPart('previousYear'));
    await clickOn(tester, toolsPart('nextYear'));
    await tester.pumpAndSettle();

    expect(shown.asks, ['year -1', 'year 1']);
  });

  testWidgets('each option asks for what it says', (tester) async {
    final shown = await pumpHeatmapTools(tester);

    for (final part in [
      'measure:done',
      'measure:hours',
      'measure:rate',
      'unit:day',
      'unit:week',
      'unit:month',
      'unit:year',
    ]) {
      await clickOn(tester, toolsPart(part));
      await tester.pumpAndSettle();
    }

    expect(shown.asks, [
      'measure done',
      'measure hours',
      'measure rate',
      'unit day',
      'unit week',
      'unit month',
      'unit year',
    ]);
  });

  testWidgets('the chosen option is lit and bold, and the mouse lights another '
      'one without making it bold', (tester) async {
    await pumpHeatmapTools(
      tester,
      choice: const HeatChoice(measure: HeatMeasure.hours, unit: HeatUnit.day),
    );
    final colors = clayPalette(Tone.dark);

    expect(groundOf(tester, toolsPart('measure:hours')), colors.bg3);
    expect(styleOf(tester, 'horas')?.color, colors.fg);
    expect(styleOf(tester, 'horas')?.fontWeight, FontWeight.w600);
    expect(groundOf(tester, toolsPart('unit:day')), colors.bg3);
    expect(groundOf(tester, toolsPart('measure:done')), isNull);
    expect(styleOf(tester, 'feitas')?.color, colors.fg2);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(toolsPart('measure:done')));
    await tester.pumpAndSettle();

    expect(groundOf(tester, toolsPart('measure:done')), colors.bg3);
    expect(styleOf(tester, 'feitas')?.color, colors.fg);
    expect(styleOf(tester, 'feitas')?.fontWeight, FontWeight.w400);
  });

  testWidgets('another choice is lit at once, as today, which draws the bar '
      'again', (tester) async {
    await pumpHeatmapTools(tester);
    final colors = clayPalette(Tone.dark);

    await clickOn(tester, toolsPart('measure:hours'));
    await tester.pump();

    expect(groundOf(tester, toolsPart('measure:hours')), colors.bg3);
    expect(styleOf(tester, 'horas')?.color, colors.fg);
    expect(groundOf(tester, toolsPart('measure:done')), isNull);
    expect(styleOf(tester, 'feitas')?.color, colors.fg2);
  });

  testWidgets('the light of an option takes the time of a hover', (
    tester,
  ) async {
    await pumpHeatmapTools(tester);
    final colors = clayPalette(Tone.dark);
    Color? ink() => styleOf(tester, 'horas')?.color;
    Color? ground() => groundOf(tester, toolsPart('measure:hours'));
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(toolsPart('measure:hours')));
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 70));
    expect(ink(), isNot(colors.fg2));
    expect(ink(), isNot(colors.fg));
    expect(ground()?.a, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 60));
    expect(ink(), isNot(colors.fg));
    expect(ground(), isNot(colors.bg3));
    await tester.pump(const Duration(milliseconds: 10));
    expect(ink(), colors.fg);
    expect(ground(), colors.bg3);
  });

  testWidgets('it is 40 px high in one line and 75 in two', (tester) async {
    await pumpHeatmapTools(tester);
    expect(tester.getSize(toolsPart('tools')).height, 40);

    await pumpHeatmapTools(tester, width: 946, isNarrow: true);
    expect(tester.getSize(toolsPart('tools')).height, 75);
  });

  testWidgets('a reading that failed is said in red in the place of the '
      'legend', (tester) async {
    await pumpHeatmapTools(tester, hasFailed: true);

    final failure = styleOf(tester, readFailureText);
    expect(failure?.color, clayPalette(Tone.dark).red);
    expect(toolsPart('legend'), findsNothing);
    expect(tester.getTopRight(toolsPart('failure')).dx, moreOrLessEquals(1874));
    expect(tester.getSize(toolsPart('tools')).height, 40);
  });

  testWidgets('where what the failure says does not fit, the bar breaks', (
    tester,
  ) async {
    // The legend would fit here.
    await pumpHeatmapTools(tester, width: 1150);
    expect(tester.getSize(toolsPart('tools')).height, 40);

    await pumpHeatmapTools(tester, width: 1150, hasFailed: true);

    expect(tester.getSize(toolsPart('tools')).height, 75);
    expect(tester.getTopRight(toolsPart('failure')).dx, moreOrLessEquals(1138));
  });
}
