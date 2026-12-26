import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/board/form/pickers/hour_row.dart';

import '../../../../support/fonts/letters_row.dart';
import '../../../../support/fonts/load_app_fonts.dart';
import '../../../../support/pump/pump_themed.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    testWidgets('in ${font.name}, the length stands on the row of the hour, '
        'which is 1 px down', (tester) async {
      await pumpThemed(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 150,
            child: HourRow(
              ClockTime(14, 0),
              length: '1h30',
              isChosen: false,
              onPressed: () {},
            ),
          ),
        ),
        font: font,
      );

      final hour = find.text('14:00');
      expect(tester.getTopLeft(hour).dy, 1);
      expect(
        lettersRow(tester, find.text('1h30'), font),
        lettersRow(tester, hour, font),
      );
    });
  }
}
