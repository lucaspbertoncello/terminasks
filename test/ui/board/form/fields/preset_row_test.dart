import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/input/show_tooltip.dart';
import '../../../../support/pixels/ground_of.dart';
import '../../../../support/pixels/style_of.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

void main() {
  testWidgets('each stretch changes the two hours at once, and lights up', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await tester.tap(formPart('preset:2'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(shown.log, ['preset morning']);
    final accent = clayPalette(Tone.dark).accent;
    expect(groundOf(tester, formPart('preset:2')), fadeColor(accent, 0.14));
    expect(groundOf(tester, formPart('preset:0')), isNull);
    expect(styleOf(tester, 'manhã')?.fontWeight, FontWeight.w600);
    expect(styleOf(tester, 'tarde')?.fontWeight, FontWeight.w400);
  }, variant: onWindows);

  testWidgets('the lit one stays lit under the mouse', (tester) async {
    await pumpTaskForm(tester);
    final colors = clayPalette(Tone.dark);

    await (await addMouse(tester))
        .moveTo(tester.getCenter(formPart('preset:0')));
    await tester.pumpAndSettle();

    expect(
      groundOf(tester, formPart('preset:0')),
      fadeColor(colors.accent, 0.14),
    );
  }, variant: onWindows);

  testWidgets('under the mouse the letters change along with the ground', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: essayForm());
    final colors = clayPalette(Tone.dark);
    expect(styleOf(tester, 'manhã')?.color, colors.fg2);

    await (await addMouse(tester))
        .moveTo(tester.getCenter(formPart('preset:2')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(
      styleOf(tester, 'manhã')?.color,
      isNot(anyOf(colors.fg2, colors.fg)),
    );

    await tester.pump(const Duration(milliseconds: 71));
    expect(styleOf(tester, 'manhã')?.color, colors.fg);
  }, variant: onWindows);

  testWidgets('Enter on a stretch chooses it and does not save', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    // Past the description, the note, the day and the two hours.
    for (var press = 0; press < 6; press++) {
      await pressTab(tester);
    }
    shown.log.clear();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(shown.log, ['preset any']);
  }, variant: onWindows);

  for (final preset in DayPreset.values) {
    testWidgets('the tip of ${preset.label} is its hours', (tester) async {
      await pumpTaskForm(tester);

      await showTooltip(
        tester,
        tester.getCenter(formPart('preset:${preset.index}')),
      );

      expect(find.text(preset.hint), findsOneWidget);
    }, variant: onWindows);
  }
}
