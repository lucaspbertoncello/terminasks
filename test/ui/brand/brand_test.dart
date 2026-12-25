import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/brand/brand.dart';
import 'package:terminasks/ui/brand/brand_mark.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_themed.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('the name is bold body text, in ${tone.code}', (tester) async {
      await pumpThemed(tester, const Center(child: Brand()), tone: tone);

      final style = styleOf(tester, 'terminasks');

      expect(style?.fontSize, 15);
      expect(style?.fontWeight, FontWeight.w700);
      expect(style?.color, clayPalette(tone).fg);
    });
  }

  testWidgets('one character apart from the mark', (tester) async {
    await pumpThemed(tester, const Center(child: Brand()));

    final gap =
        tester.getTopLeft(find.text('terminasks')).dx -
        tester.getTopRight(find.byType(BrandMark)).dx;

    expect(gap, moreOrLessEquals(9, epsilon: 0.05));
  });

  testWidgets('it is read once, by its name', (tester) async {
    await pumpThemed(tester, const Center(child: Brand()));

    expect(find.semantics.byLabel('terminasks'), findsOne);
  });
}
