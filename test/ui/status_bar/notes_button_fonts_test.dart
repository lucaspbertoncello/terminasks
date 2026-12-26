import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/status_bar/notes_button.dart';

import '../../support/fonts/letters_row.dart';
import '../../support/fonts/load_app_fonts.dart';
import '../../support/pump/pump_themed.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    testWidgets('in ${font.name}, the mark ends 2 px above the row of the '
        'letters', (tester) async {
      await pumpThemed(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: NotesButton(isOpen: false, hasNotes: true, onPressed: () {}),
        ),
        font: font,
      );

      expect(
        tester.getRect(find.byKey(const ValueKey('mark'))).bottom,
        lettersRow(tester, find.text('notas'), font) - 2,
      );
    });
  }
}
