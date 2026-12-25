import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../support/pump/pump_gate.dart';

void main() {
  late List<AppSound> played;

  setUp(() => played = []);

  testWidgets('hands to the app who plays the sounds', (tester) async {
    await pumpGate(tester, first: readyStartup(), playSound: played.add);

    tester.container().read(soundPlayerProvider)(AppSound.tick);

    expect(played, [AppSound.tick]);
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
