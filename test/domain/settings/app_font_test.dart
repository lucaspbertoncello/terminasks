import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';

import '../../support/oracle/oracle_commands.dart';

void main() {
  test('the fonts are the ones of today, in the same order', () {
    expect([
      for (final font in AppFont.values) (code: font.code, name: font.label),
    ], oracleFonts());
  });

  test('the standard font is the one of an app with nothing saved', () {
    expect(standardFont, AppFont.geist);
    expect(fontFromSaved(null).font, standardFont);
  });

  test('after each font comes the next one, and after the last the first', () {
    expect(AppFont.geist.next, AppFont.jetbrains);
    expect(AppFont.ubuntu.next, AppFont.martian);
    expect(AppFont.martian.next, AppFont.geist);
  });

  group('fontStartingWith', () {
    const typed = {
      'jet': AppFont.jetbrains,
      'JETBRAINS': AppFont.jetbrains,
      's': AppFont.source,
      'so': AppFont.source,
      'sp': AppFont.space,
      'ubuntu': AppFont.ubuntu,
      'ubúntu': AppFont.ubuntu,
    };
    for (final MapEntry(key: text, value: font) in typed.entries) {
      test('finds ${font.name} with "$text"', () {
        expect(fontStartingWith(text), font);
      });
    }

    // The label does not count, and neither does what goes past the code.
    for (final text in ['ibm', 'geist mono', 'azul', '', '  ']) {
      test('finds nothing with "$text"', () {
        expect(fontStartingWith(text), isNull);
      });
    }
  });

  group('fontFromSaved', () {
    for (final font in AppFont.values) {
      test('reads back the code of ${font.name}', () {
        expect(fontFromSaved(font.code), (font: font, unknown: null));
      });
    }

    test('starts with Geist Mono when nothing was saved', () {
      expect(fontFromSaved(null), (font: AppFont.geist, unknown: null));
    });

    for (final text in ['sp', 'azul']) {
      test('falls back to Geist Mono and tells that "$text" is no code', () {
        expect(fontFromSaved(text), (font: AppFont.geist, unknown: text));
      });
    }
  });
}
