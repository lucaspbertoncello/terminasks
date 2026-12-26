import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../support/look/letters_baseline.dart';
import '../../support/look/written_text.dart';
import '../../support/pixels/capture_pixels.dart';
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

  testWidgets('a text in two styles stands as high as one in a single style', (
    tester,
  ) async {
    final style = TerminalTypography(font: AppFont.geist).small
        .copyWith(color: const Color(0xFFFFFFFF));
    await pumpThemed(
      tester,
      RepaintBoundary(
        key: capturedKey,
        child: Align(
          alignment: Alignment.topLeft,
          // The end does not say how the space of the line is divided.
          child: Text.rich(
            TextSpan(
              text: 'Hora ',
              style: style,
              children: const [
                TextSpan(
                  text: 'certa',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
      physicalSize: const Size(200, 40),
    );

    final photo = await capturePixels(tester);
    final run = writtenRuns(tester.element(find.byType(RichText))).first;
    expect(lettersBaseline(photo, run), 14);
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
