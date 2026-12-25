import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/hero/day_clock.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('it shows the hour, and the seconds apart and faint', (
    tester,
  ) async {
    final colors = clayPalette(Tone.dark);

    await _pump(tester, DateTime(2026, 12, 24, 9, 5, 7));

    expect(find.text('09:05'), findsOneWidget);
    expect(find.text(':07'), findsOneWidget);
    expect(styleOf(tester, '09:05')!.color, colors.fg);
    expect(styleOf(tester, '09:05')!.fontSize, 22);
    expect(styleOf(tester, ':07')!.color, colors.fg3);
    expect(styleOf(tester, ':07')!.fontSize, 15);
  });

  testWidgets('it shows the moment that it is given', (tester) async {
    await _pump(tester, DateTime(2026, 12, 24, 23, 59, 59));
    await _pump(tester, DateTime(2026, 12, 25));

    expect(find.text('00:00'), findsOneWidget);
    expect(find.text(':00'), findsOneWidget);
  });
}

Future<void> _pump(WidgetTester tester, DateTime now) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: DayClock(now: now),
    ),
  );
}
