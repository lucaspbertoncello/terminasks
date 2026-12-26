import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_shell.dart';
import '../../support/sound/recorded_sounds.dart';

const String _unknown = 'E186: fonte não encontrada: azul';
const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';
const WriteFailure _refusal = WriteFailure(isDiskFull: false, cause: 'busy');

void main() {
  testWidgets('says that the saved font is unknown for 2,6 s, as a failure '
      'that is heard', (tester) async {
    final sounds = RecordedSounds();
    await pumpShell(
      tester,
      home: const AppShell(unknownFont: 'azul'),
      playSound: sounds.play,
    );
    await tester.pump();

    expect(styleOf(tester, _unknown)?.color, clayPalette(Tone.dark).red);
    expect(sounds.asked, [AppSound.error]);

    await tester.pump(const Duration(milliseconds: 2599));
    expect(find.text(_unknown), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_unknown), findsNothing);
  });

  testWidgets('it takes the place of an unknown tone', (tester) async {
    await pumpShell(
      tester,
      home: const AppShell(unknownTone: 'sepia', unknownFont: 'azul'),
    );
    await tester.pump();

    expect(find.text(_unknown), findsOneWidget);
    expect(find.textContaining('modo desconhecido'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a day that was not turned takes its place, and stays 7 s', (
    tester,
  ) async {
    await pumpShell(
      tester,
      home: const AppShell(unknownFont: 'azul', rolloverFailure: _refusal),
    );
    await tester.pump();

    expect(find.text(_refused), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 6999));
    expect(find.text(_refused), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text(_refused), findsNothing);
    expect(find.text(_unknown), findsNothing);
  });
}
