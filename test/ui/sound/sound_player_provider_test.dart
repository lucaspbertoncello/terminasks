import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

void main() {
  test('nobody plays the sounds until the startup says who', () {
    final play = ProviderContainer.test().read(soundPlayerProvider);

    for (final sound in AppSound.values) {
      expect(() => play(sound), returnsNormally);
    }
  });
}
