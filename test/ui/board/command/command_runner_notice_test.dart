import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/command/command_runner_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/font/initial_font_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/initial_sound_on_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/tone/initial_tone_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/oracle/oracle_commands.dart';
import '../../../support/oracle/oracle_file.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/sound/recorded_sounds.dart';

// What today's app was not asked to do when the commands were measured: only
// what it asked for was written down.
const Set<String> _onlyAsked = {
  'openDay',
  'openCategories',
  'openRoutines',
  'openBackups',
  'openHelp',
  'toggleNotes',
};

void main() {
  final scene = oracleCommandScene();

  /// The app as today's app was when [run] was typed in it.
  Future<ProviderContainer> pumpApp(OracleRun run, RecordedSounds sounds) {
    return boardContainer(
      categories: scene.categories,
      overrides: [
        initialViewProvider.overrideWithValue(run.view),
        initialFontProvider.overrideWithValue(run.font),
        initialToneProvider.overrideWithValue(run.tone),
        initialSoundOnProvider.overrideWithValue(run.isSoundOn),
        soundPlayerProvider.overrideWithValue(sounds.play),
      ],
    );
  }

  for (final (index, run) in oracleRuns().indexed) {
    if (run.request == 'showView') {
      test('command $index, "${run.text}" from the ${run.view.name}, puts on '
          'screen the view of today, and tells it when it is '
          'another', () async {
        final sounds = RecordedSounds();
        final container = await pumpApp(run, sounds);
        final asked = AppView.values.byName(run.value! as String);
        final isAnother = asked != run.view;

        await container.read(commandRunnerProvider).run(run.text);

        expect(container.read(viewProvider), asked);
        expect(
          container.read(statusMessageProvider)?.text,
          isAnother ? 'ver: ${asked.code}' : null,
        );
        expect(sounds.asked, [if (isAnother) AppSound.navigate]);
      });
      continue;
    }
    testWidgets('command $index, "${run.text}", tells and plays what it does '
        'today', (tester) async {
      final sounds = RecordedSounds();
      final container = await pumpUntilDone(tester, () async {
        final container = await pumpApp(run, sounds);
        await boardLoaded(container);
        return container;
      });
      container.read(openDayProvider.notifier).open(scene.openDay);
      sounds.clear();

      await pumpUntilDone(tester, () async {
        await container.read(commandRunnerProvider).run(run.text);
        return true;
      });

      final message = container.read(statusMessageProvider);
      expect(message?.text, run.notice);
      if (!_onlyAsked.contains(run.request)) {
        // The failures are heard by the shell of the app.
        expect(sounds.asked, [
          for (final sound in run.sounds)
            if (sound != AppSound.error) sound,
        ]);
      }
      if (run.request == 'openDay') {
        expect(container.read(openDayProvider), oracleDay(run.value));
      }
      if (message == null) {
        return;
      }
      expect(message.kind == StatusMessageKind.failure, run.isError);
      expect(message.kind == StatusMessageKind.success, !run.isError);
      const instant = Duration(milliseconds: 1);
      await tester.pump(run.duration - instant);
      expect(container.read(statusMessageProvider), isNotNull);
      await tester.pump(instant);
      expect(container.read(statusMessageProvider), isNull);
    });
  }
}
