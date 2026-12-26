import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

import 'pump_themed.dart';

void main() {
  testWidgets('the child gets the screen and the theme asked for', (
    tester,
  ) async {
    const child = SizedBox();

    await pumpThemed(
      tester,
      child,
      tone: Tone.light,
      pixelRatio: 1.25,
      isMotionReduced: true,
    );

    final context = tester.element(find.byWidget(child));
    expect(tester.getSize(find.byWidget(child)), const Size(1536, 864));
    expect(MediaQuery.devicePixelRatioOf(context), 1.25);
    expect(
      TerminalTheme.of(context),
      TerminalThemeData(
        tone: Tone.light,
        font: AppFont.geist,
        pixelRatio: 1.25,
        isMotionReduced: true,
      ),
    );
  });

  testWidgets('Tab moves the focus, Enter and Space press', (tester) async {
    var presses = 0;
    await pumpThemed(
      tester,
      FocusableActionDetector(
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => presses++,
          ),
        },
        child: const SizedBox(),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(presses, 2);
  });
}
