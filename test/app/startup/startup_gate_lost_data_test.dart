import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/backup/day_copies.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_gate.dart';
import '../../support/pump/pump_restore.dart';
import '../../support/sound/recorded_sounds.dart';

const String _lost =
    'não achei os seus dados e comecei do zero · as cópias estão em :copia';

/// What the bar says of data that were gone.
void main() {
  testWidgets('it says in red, for 7 s and with the sound of an error, that '
      'the app began again and where the copies are', (tester) async {
    final sounds = RecordedSounds();
    await pumpGate(
      tester,
      first: readyStartup(hasLostData: true),
      playSound: sounds.play,
    );
    await tester.pump();

    expect(styleOf(tester, _lost)?.color, clayPalette(Tone.dark).red);
    expect(sounds.asked, [AppSound.error]);
    await tester.pump(const Duration(milliseconds: 6999));
    expect(find.text(_lost), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_lost), findsNothing);
  });

  for (final (how, failure) in [
    ('went well', null),
    ('failed', const RestoreFailure(RestoreProblem.inUse)),
  ]) {
    testWidgets('after a swap that $how, it is the only thing that is said', (
      tester,
    ) async {
      final folder = FakeBackupFolder()..swapFailsWith = failure;
      await pumpGate(
        tester,
        first: readyStartup(backups: folder),
        load: () async => readyStartup(hasLostData: true),
      );
      await waitForDatabase(tester);

      await pumpRestored(tester, copyOfYesterday);

      expect(find.text(_lost), findsOneWidget);
      await tester.pump(const Duration(seconds: 7));
      expect(find.textContaining('restaurei'), findsNothing);
      expect(find.textContaining('não consegui'), findsNothing);
    });
  }
}
