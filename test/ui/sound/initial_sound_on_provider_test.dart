import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';

void main() {
  test('the sound is on until the startup says how it was left', () {
    expect(ProviderContainer.test().read(initialSoundOnProvider), isTrue);
  });
}
