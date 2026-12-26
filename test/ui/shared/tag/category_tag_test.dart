import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/tag/category_tag.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

Future<void> _pump(WidgetTester tester, String name, {double width = 400}) {
  final style = TerminalTypography(font: AppFont.geist).spacedSmall;
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: CategoryTag(
          Category(id: 'a', name: name, color: CategoryColor.green),
          style: style,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('writes the tag of the category, in its color and in the style '
      'it is given', (tester) async {
    await _pump(tester, 'Saúde');

    final style = styleOf(tester, '+saúde');
    expect(style?.color, clayPalette(Tone.dark).green);
    expect(style?.fontSize, 13);
    expect(tester.getSize(find.byType(CategoryTag)), const Size(47, 24));
  });

  testWidgets('a name that does not fit ends on the same line', (tester) async {
    await _pump(tester, 'Categoria de exemplo 1', width: 60);

    expect(tester.getSize(find.byType(CategoryTag)), const Size(60, 24));
    expect(tester.takeException(), isNull);
  });
}
