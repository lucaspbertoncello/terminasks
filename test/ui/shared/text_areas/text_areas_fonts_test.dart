import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';

import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/pump/pump_text_areas.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final font in AppFont.values) {
    testWidgets('a letter of another font moves no piece in ${font.label}', (
      tester,
    ) async {
      final seen = <ValueListenable<List<Rect>>>[];
      await pumpTextAreas(
        tester,
        const [TextSpan(text: 'aa\nb↗')],
        areas: [
          pressedArea(0, 2, seen: seen),
          pressedArea(3, 5, seen: seen),
        ],
        font: font,
      );

      final [plain, mixed] = [for (final it in seen) it.value.single];
      expect(mixed.top, plain.top + 24);
      expect(mixed.height, plain.height);
      expect(tester.getSize(textWithAreas).height, 48);
    });
  }
}
