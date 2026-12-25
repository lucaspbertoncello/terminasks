import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/clock_text.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/oracle/measured_moment.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_bar_part.dart';

const Widget _clock = Align(alignment: Alignment.topLeft, child: ClockText());

void main() {
  for (final tone in Tone.values) {
    testWidgets('writes the moment in the faint ink, in ${tone.code}', (
      tester,
    ) async {
      await pumpBarPart(tester, _clock, tone: tone);

      final style = styleOf(tester, 'qui 24 dez 14:36');
      expect(style?.color, clayPalette(tone).fg3);
      expect(style?.fontSize, 13);
    });
  }

  testWidgets('moves on with the time', (tester) async {
    var now = measuredMoment;
    await pumpBarPart(tester, _clock, readNow: () => now);

    now = DateTime(2026, 12, 24, 14, 37);
    await tester.pump(const Duration(seconds: 15));

    expect(find.text('qui 24 dez 14:37'), findsOneWidget);
    expect(find.text('qui 24 dez 14:36'), findsNothing);
  });
}
