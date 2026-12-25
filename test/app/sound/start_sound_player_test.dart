import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/sound/start_sound_player.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// Keeps every file of the app waiting, and gives the list of the ones asked.
///
/// They never answer: the isolate that would play them is not made.
List<String> _holdFiles(WidgetTester tester) {
  final asked = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMessageHandler('flutter/assets', (message) {
    asked.add(utf8.decode(Uint8List.sublistView(message ?? ByteData(0))));
    return Completer<ByteData?>().future;
  });
  addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));
  return asked;
}

void main() {
  testWidgets('in Windows, the player is there before any file answers, and '
      'is silent until then', (tester) async {
    final asked = _holdFiles(tester);

    final play = startSoundPlayer(
      operatingSystem: 'windows',
      executable: r'C:\terminasks\terminasks.exe',
    );
    await tester.pump();

    expect(asked, isNotEmpty);
    expect(asked, everyElement(startsWith('assets/sounds/')));
    for (final sound in AppSound.values) {
      expect(() => play(sound), returnsNormally);
    }
  });

  for (final system in ['linux', 'macos']) {
    // What it plays is not asked here: it would run a program.
    testWidgets('in $system, the app loads no sound', (tester) async {
      final asked = _holdFiles(tester);

      startSoundPlayer(operatingSystem: system, executable: '/app/terminasks');
      await tester.pump();

      expect(asked, isEmpty);
    });
  }
}
