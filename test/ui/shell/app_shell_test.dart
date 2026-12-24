import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/ground_of.dart';
import '../../support/pump_shell.dart';
import '../../support/style_of.dart';

const String _unknown = 'E187: modo desconhecido: sepia · use claro ou escuro';

void main() {
  testWidgets('says that the saved tone is unknown for 2,6 s', (tester) async {
    await pumpShell(tester, home: const AppShell(unknownTone: 'sepia'));
    await tester.pump();

    expect(styleOf(tester, _unknown)?.color, clayPalette(Tone.dark).red);
    expect(tester.takeAnnouncements().map((said) => said.message), [_unknown]);

    await tester.pump(const Duration(milliseconds: 2599));
    expect(find.text(_unknown), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_unknown), findsNothing);
  });

  testWidgets('says nothing when the tone is known', (tester) async {
    await pumpShell(tester);
    await tester.pump();

    expect(find.textContaining('modo desconhecido'), findsNothing);
    expect(tester.takeAnnouncements(), isEmpty);
  });

  testWidgets('a new tone changes the bar at the top at once and the ground '
      'in 300 ms', (tester) async {
    final from = clayPalette(Tone.dark);
    final to = clayPalette(Tone.light);
    await pumpShell(tester);
    expect(_ground(tester, 'ground'), from.bg);

    await pressToneKey(tester);
    await tester.pump();
    expect(_ground(tester, 'titleBar'), to.bg1);
    expect(_ground(tester, 'ground'), from.bg);

    await tester.pump(const Duration(milliseconds: 150));
    expect(
      _ground(tester, 'ground'),
      Color.lerp(from.bg, to.bg, Curves.ease.transform(0.5)),
    );
    await tester.pump(const Duration(milliseconds: 140));
    expect(_ground(tester, 'ground'), isNot(to.bg));
    await tester.pump(const Duration(milliseconds: 10));
    expect(_ground(tester, 'ground'), to.bg);
    await tester.pump(const Duration(seconds: 2));
  });
}

Color? _ground(WidgetTester tester, String piece) {
  final found = find.byKey(ValueKey(piece));
  // The bar at the top is itself the box.
  final widget = tester.widget(found);
  return widget is DecoratedBox
      ? (widget.decoration as BoxDecoration).color
      : groundOf(tester, found);
}
