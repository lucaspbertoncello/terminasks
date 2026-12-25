import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/button/bar_button_face.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

final Finder _face = find.byType(BarButtonFace);
final Finder _name = find.byKey(const ValueKey('name'));
final Finder _before = find.byKey(const ValueKey('before'));
final Finder _after = find.byKey(const ValueKey('after'));

Future<void> _pumpFace(WidgetTester tester, {bool isLit = false}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: BarButtonFace(
        name: 'notas',
        nameKey: const ValueKey('name'),
        isLit: isLit,
        before: const [SizedBox.square(key: ValueKey('before'), dimension: 8)],
        after: const [SizedBox.square(key: ValueKey('after'), dimension: 4)],
      ),
    ),
  );
}

void main() {
  testWidgets('is 24 px high, with the name between what comes before and '
      'after it', (tester) async {
    await _pumpFace(tester);

    expect(tester.getSize(_face).height, 24);
    // 0,8 of a character at each side.
    expect(tester.getRect(_before).left, 6);
    expect(tester.getRect(_name), const Rect.fromLTWH(14, 2, 39, 20));
    expect(tester.getRect(_after).left, tester.getRect(_name).right);
    expect(tester.getRect(_face).right, tester.getRect(_after).right + 6);
  });

  testWidgets('its ground and its name light up in 140 ms', (tester) async {
    final colors = clayPalette(Tone.dark);
    await _pumpFace(tester);
    expect(groundOf(tester, _face), isNull);
    expect(styleOf(tester, 'notas')?.color, colors.fg2);

    await _pumpFace(tester, isLit: true);
    await tester.pump(const Duration(milliseconds: 130));
    expect(groundOf(tester, _face), isNot(colors.bg3));
    expect(styleOf(tester, 'notas')?.color, isNot(colors.fg));
    await tester.pump(const Duration(milliseconds: 10));

    expect(groundOf(tester, _face), colors.bg3);
    expect(styleOf(tester, 'notas')?.color, colors.fg);
  });
}
