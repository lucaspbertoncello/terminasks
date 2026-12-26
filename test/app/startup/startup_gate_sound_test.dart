import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/sound/sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../support/input/press_tone_key.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_gate.dart';

void main() {
  late List<AppSound> played;

  setUp(() => played = []);

  testWidgets('hands to the app who plays the sounds', (tester) async {
    await pumpGate(tester, first: readyStartup(), playSound: played.add);

    tester.container().read(soundPlayerProvider)(AppSound.tick);

    expect(played, [AppSound.tick]);
  });

  for (final isOn in [true, false]) {
    testWidgets('opens the app with the sound ${isOn ? 'on' : 'off'}, as it '
        'was left', (tester) async {
      await pumpGate(
        tester,
        first: readyStartup(isSoundOn: isOn),
        playSound: played.add,
      );
      await waitForDatabase(tester);

      await pressToneKey(tester);
      await tester.pump(const Duration(seconds: 2));

      expect(tester.container().read(soundOnProvider), isOn);
      expect(played, [if (isOn) AppSound.navigate]);
    });
  }

  testWidgets('the screen of the data that did not open is silent', (
    tester,
  ) async {
    await pumpGate(tester, first: failedStartup, playSound: played.add);

    tester.container().read(playSoundProvider)(AppSound.open);

    expect(played, isEmpty);
  });

  testWidgets('trying again keeps who plays the sounds', (tester) async {
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(),
      playSound: played.add,
    );
    await tester.tap(find.text('tentar de novo'));
    await tester.pumpAndSettle();

    tester.container().read(soundPlayerProvider)(AppSound.save);

    expect(played, [AppSound.save]);
  });
}
