import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

void main() {
  test('each tone has the code that is saved and the label on screen', () {
    expect(Tone.dark.code, 'dark');
    expect(Tone.dark.label, 'escuro');
    expect(Tone.light.code, 'light');
    expect(Tone.light.label, 'claro');
  });

  test('the opposite of a tone is the other one', () {
    expect(Tone.dark.opposite, Tone.light);
    expect(Tone.light.opposite, Tone.dark);
  });

  group('toneFromSaved', () {
    for (final tone in Tone.values) {
      test('reads back the code of ${tone.name}', () {
        expect(toneFromSaved(tone.code), (tone: tone, unknown: null));
      });
    }

    test('starts dark when nothing was saved', () {
      expect(toneFromSaved(null), (tone: Tone.dark, unknown: null));
    });

    test('falls back to dark and tells the code it does not know', () {
      expect(toneFromSaved('sepia'), (tone: Tone.dark, unknown: 'sepia'));
    });
  });
}
