import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/fonts/load_app_fonts.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_command_line.dart';
import '../../../support/pump/pump_layers.dart';

/// The names of the suggestions that say to be in use.
List<String?> _inUse(WidgetTester tester) {
  return [
    for (final (index, note) in hintNotes(tester).indexed)
      if (note?.endsWith('· em uso') ?? false) hintNames(tester)[index],
  ];
}

void main() {
  setUpAll(() => loadAppFont(AppFont.plex));

  for (final font in [AppFont.geist, AppFont.plex]) {
    testWidgets('with ${font.code} on the screen, it is the only font in use', (
      tester,
    ) async {
      await pumpCommandLine(tester, font: font);
      await writeText(tester, 'fonte ');

      expect(hintNames(tester), hasLength(AppFont.values.length));
      expect(_inUse(tester), ['fonte ${font.code}']);
    }, variant: onWindows);
  }

  for (final tone in Tone.values) {
    testWidgets('in ${tone.code}, it is the only tone in use', (tester) async {
      await pumpCommandLine(tester, tone: tone);
      await writeText(tester, 'modo ');

      expect(hintNames(tester), hasLength(Tone.values.length));
      expect(_inUse(tester), ['modo ${tone.label}']);
    }, variant: onWindows);
  }
}
