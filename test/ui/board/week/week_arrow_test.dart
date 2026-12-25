import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/week/week_arrow.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

final Finder _arrow = find.byType(WeekArrow);

void main() {
  testWidgets('it is faint at rest and lit under the mouse', (tester) async {
    final colors = clayPalette(Tone.dark);
    var presses = 0;
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox.square(
          dimension: 28,
          child: WeekArrow.previous(onPressed: () => presses++),
        ),
      ),
    );
    expect(groundOf(tester, _arrow), isNull);
    expect(styleOf(tester, '«')!.color, colors.fg3);

    await (await addMouse(tester)).moveTo(tester.getCenter(_arrow));
    await tester.pumpAndSettle();
    await tester.tap(_arrow);

    expect(groundOf(tester, _arrow), colors.bg3);
    expect(styleOf(tester, '«')!.color, colors.fg);
    expect(presses, 1);
  });

  testWidgets('with reduced motion it is lit at once', (tester) async {
    final colors = clayPalette(Tone.dark);
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox.square(
          dimension: 28,
          child: WeekArrow.previous(onPressed: () {}),
        ),
      ),
      isMotionReduced: true,
    );

    await (await addMouse(tester)).moveTo(tester.getCenter(_arrow));
    await tester.pump();

    expect(groundOf(tester, _arrow), colors.bg3);
    expect(styleOf(tester, '«')!.color, colors.fg);
  });
}
