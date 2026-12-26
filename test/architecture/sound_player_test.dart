import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Whoever took the player itself would play with the sound off.
  test('only who asks whether the sound is on, and the startup, take the '
      'player', () {
    final takers = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            file.readAsStringSync().contains('soundPlayerProvider'))
          file.uri.pathSegments.last,
    ];

    expect(
      takers,
      unorderedEquals([
        'sound_player_provider.dart',
        'play_sound_provider.dart',
        'startup_gate.dart',
      ]),
    );
  });
}
