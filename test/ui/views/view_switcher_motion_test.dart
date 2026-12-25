import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/input/add_mouse.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_view_switcher.dart';

void main() {
  final colors = clayPalette(Tone.dark);

  testWidgets('the marker is behind the view that is shown, which is written '
      'heavier and in the full ink', (tester) async {
    await pumpViewSwitcher(tester);

    expect(
      tester.getRect(viewMarker),
      tester.getRect(viewOption(AppView.board)),
    );
    expect(groundOf(tester, viewMarker), colors.bg3);
    expect(styleOf(tester, 'quadro')?.color, colors.fg);
    expect(styleOf(tester, 'quadro')?.fontWeight, FontWeight.w600);
    expect(styleOf(tester, 'agenda')?.color, colors.fg3);
    expect(styleOf(tester, 'agenda')?.fontWeight, FontWeight.w400);
  });

  testWidgets('the marker slides to the view that is shown', (tester) async {
    final switcher = await pumpViewSwitcher(tester);
    final from = tester.getRect(viewMarker).left;
    final to = tester.getRect(viewOption(AppView.agenda)).left;

    switcher.shown.value = AppView.agenda;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 170));
    // Half of the time: the curve of what changes place has all but arrived.
    final half = const Cubic(0.16, 1, 0.3, 1).transform(0.5);
    expect(
      tester.getRect(viewMarker).left,
      moreOrLessEquals(from + (to - from) * half, epsilon: 0.1),
    );
    await tester.pump(const Duration(milliseconds: 160));
    expect(tester.getRect(viewMarker).left, lessThan(to));
    await tester.pump(const Duration(milliseconds: 11));

    expect(tester.getRect(viewMarker).left, to);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('with reduced motion the marker and the letters change at once', (
    tester,
  ) async {
    final switcher = await pumpViewSwitcher(tester, isMotionReduced: true);

    switcher.shown.value = AppView.agenda;
    await tester.pump();

    expect(
      tester.getRect(viewMarker),
      tester.getRect(viewOption(AppView.agenda)),
    );
    expect(styleOf(tester, 'agenda')?.color, colors.fg);
  });

  testWidgets(
    'under the mouse the letters of another view light up in 200 ms',
    (tester) async {
      await pumpViewSwitcher(tester);
      final mouse = await addMouse(tester);
      Color? ink() => styleOf(tester, 'agenda')?.color;

      await mouse.moveTo(tester.getCenter(viewOption(AppView.agenda)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(ink(), isNot(anyOf(colors.fg3, colors.fg)));
      await tester.pump(const Duration(milliseconds: 90));
      expect(ink(), isNot(colors.fg));
      await tester.pump(const Duration(milliseconds: 11));

      expect(ink(), colors.fg);
      expect(styleOf(tester, 'agenda')?.fontWeight, FontWeight.w400);
    },
  );

  testWidgets('the weight of the letters changes at once, and only the ink '
      'fades', (tester) async {
    final switcher = await pumpViewSwitcher(tester);

    switcher.shown.value = AppView.agenda;
    await tester.pump();

    expect(styleOf(tester, 'agenda')?.fontWeight, FontWeight.w600);
    expect(styleOf(tester, 'quadro')?.fontWeight, FontWeight.w400);
    expect(styleOf(tester, 'agenda')?.color, colors.fg3);
  });
}
