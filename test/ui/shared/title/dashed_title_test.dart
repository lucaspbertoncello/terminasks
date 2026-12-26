import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/title/dashed_title.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pump/pump_themed.dart';

const TextStyle _style = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);

Future<Text> _pumped(WidgetTester tester, Widget title) async {
  await pumpThemed(tester, Center(child: title));
  return tester.widget<Text>(find.byType(Text));
}

List<TextSpan> _spansOf(Text text) {
  return [...?(text.textSpan! as TextSpan).children?.cast<TextSpan>()];
}

void main() {
  final colors = clayPalette(Tone.dark);

  testWidgets('a faint dash comes before the title, in one line', (
    tester,
  ) async {
    final text = await _pumped(
      tester,
      const DashedTitle('quintal', style: _style),
    );

    final [dash, title] = _spansOf(text);
    expect((dash.text, title.text), ('─ ', 'quintal'));
    expect(dash.style?.color, colors.line2);
    expect(dash.style?.fontWeight, FontWeight.w400);
    expect(title.style, isNull);
    expect(text.style, _style);
    expect(text.softWrap, isFalse);
    expect(text.strutStyle, isNull);
  });

  testWidgets('the dash may be of another ink, and the title of its own', (
    tester,
  ) async {
    const own = TextStyle(fontWeight: FontWeight.w700);
    final text = await _pumped(
      tester,
      DashedTitle(
        'quintal',
        style: _style,
        titleStyle: own,
        dashColor: colors.fg3,
      ),
    );

    final [dash, title] = _spansOf(text);
    expect(dash.style?.color, colors.fg3);
    expect(title.style, own);
  });

  testWidgets('a line that is kept does not grow with the font of the dash', (
    tester,
  ) async {
    final text = await _pumped(
      tester,
      const DashedTitle('quintal', style: _style, keepsLine: true),
    );

    expect(text.strutStyle?.forceStrutHeight, isTrue);
    expect(text.strutStyle?.fontSize, 15);
  });
}
