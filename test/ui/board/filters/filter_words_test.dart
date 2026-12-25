import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/filters/filter_words.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  final colors = clayPalette(Tone.dark);
  for (final (name, isFaint, ink) in [
    ('the faintest', true, colors.fg3),
    ('the secondary', false, colors.fg2),
  ]) {
    testWidgets('is written in $name ink, on whole pixels of width', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: FilterWords('filtrar', isFaint: isFaint),
        ),
      );

      expect(styleOf(tester, 'filtrar')?.color, ink);
      expect(tester.getSize(find.byType(FilterWords)), const Size(55, 20));
    });
  }
}
