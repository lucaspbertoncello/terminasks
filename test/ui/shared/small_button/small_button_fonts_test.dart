import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';

import '../../../support/fonts/letters_row.dart';
import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/oracle/oracle_letters.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    final rows = oracleLetters(font).rows;
    // The small text of this one stands 1 px lower than today, on any line.
    final lower = font == AppFont.plex ? 1 : 0;

    for (final (kind, row) in [
      // The line of 24 px starts right below the border.
      (SmallButtonKind.plain, 1 + rows['13/24']!),
      // It fits here, 1 px below the border.
      (SmallButtonKind.head, 2 + rows['13/24']!),
    ]) {
      testWidgets('the letters of ${kind.name} stand where a browser has them, '
          'in ${font.name}', (tester) async {
        await pumpThemed(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: SmallButton(label: 'excluir', kind: kind, onPressed: () {}),
          ),
          font: font,
        );

        expect(lettersRow(tester, find.text('excluir'), font), row + lower);
      });
    }
  }
}
