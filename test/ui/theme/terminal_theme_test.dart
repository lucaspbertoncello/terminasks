import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../support/pump/pump_themed.dart';

void main() {
  testWidgets('who reads the theme gets the new one when the tone changes', (
    tester,
  ) async {
    final seen = <Tone>[];
    final reader = _themeReader(seen);

    await pumpThemed(tester, reader);
    await pumpThemed(tester, reader, tone: Tone.light);

    expect(seen, [Tone.dark, Tone.light]);
  });

  testWidgets('who reads the theme is not built again when nothing changes', (
    tester,
  ) async {
    final seen = <Tone>[];
    final reader = _themeReader(seen);

    await pumpThemed(tester, reader);
    await pumpThemed(tester, reader);

    expect(seen, [Tone.dark]);
  });

  testWidgets('asking for a theme that is not there says so', (tester) async {
    await tester.pumpWidget(_themeReader([]));

    expect(
      tester.takeException(),
      isA<FlutterError>().having(
        (error) => error.message,
        'message',
        contains('TerminalTheme'),
      ),
    );
  });
}

/// Writes down the tone of the theme each time it is built.
Widget _themeReader(List<Tone> seen) {
  return Builder(
    builder: (context) {
      seen.add(TerminalTheme.of(context).tone);
      return const SizedBox();
    },
  );
}
