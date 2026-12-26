import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/input/press_tone_key.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pump/pump_shell.dart';

final Finder _ground = find.byKey(const ValueKey('ground'));
final Finder _titleBar = find.byKey(const ValueKey('titleBar'));

void main() {
  testWidgets('a new tone changes the bar at the top at once and the ground '
      'in 300 ms', (tester) async {
    final from = clayPalette(Tone.dark);
    final to = clayPalette(Tone.light);
    await pumpShell(tester);
    expect(groundOf(tester, _ground), from.bg);

    await pressToneKey(tester);
    await tester.pump();
    expect(groundOf(tester, _titleBar), to.bg1);
    expect(groundOf(tester, _ground), from.bg);

    await tester.pump(const Duration(milliseconds: 150));
    expect(
      groundOf(tester, _ground),
      Color.lerp(from.bg, to.bg, Curves.ease.transform(0.5)),
    );
    await tester.pump(const Duration(milliseconds: 140));
    expect(groundOf(tester, _ground), isNot(to.bg));
    await tester.pump(const Duration(milliseconds: 10));
    expect(groundOf(tester, _ground), to.bg);
    await tester.pump(const Duration(seconds: 2));
  });
}
