import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/bar_text/bar_text.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  testWidgets('is one line of small text in its color, as wide as whole '
      'pixels', (tester) async {
    final red = clayPalette(Tone.dark).red;
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: BarText('menos', color: red),
      ),
      pixelRatio: 1.25,
    );

    expect(styleOf(tester, 'menos')?.color, red);
    // Five characters of 7.8 px, 48.75 physical ones, go to 49.
    final size = tester.getSize(find.byType(BarText));
    expect(size.width, moreOrLessEquals(39.2));
    expect(size.height, moreOrLessEquals(20));
  });
}
