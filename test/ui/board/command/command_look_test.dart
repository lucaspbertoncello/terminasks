import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/database/fill_notes.dart';
import '../../../support/look/command_scene.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/today_look.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_command_line.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_layers.dart';

// What was written in the line in each state of `command_look.json`.
const Map<String, String> _written = {
  'command': '',
  'commandWord': 'no',
  'commandNew': 'nova Ligar para o contador +pes !alta @16:30',
  'commandFont': 'fonte ',
  'commandFontWord': 'fonte s',
  'commandScheme': 'tema ',
  'commandUnknown': 'zz',
  'commandSmallest': '',
};

/// How much narrower the window is in [tone] than the one measured, in the dark.
///
/// In the light, the name of the tone at the right of the line is one letter
/// shorter: this leaves the end of the line where it was.
double _narrowerBy(Tone tone) => tone == Tone.light ? 8 : 0;

void main() {
  final scene = commandScene();

  for (final tone in Tone.values) {
    for (final MapEntry(key: state, value: text) in _written.entries) {
      testWidgets('$state is the one of today, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state, file: 'command_look.json');
        await pumpDay(
          tester,
          tasks: scene.tasks,
          parts: scene.parts,
          categories: scene.categories,
          fill: (database) => fillNotes(database, scene.book),
          readNow: () => scene.now,
          tone: tone,
          physicalSize: Size(
            look.window.width - _narrowerBy(tone),
            look.window.height,
          ),
        );
        await openCommandLine(tester);
        await writeText(tester, text);
        await tester.pump();

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (_) => true,
        );

        expect(differences, isEmpty);
        expect(
          hintsBox,
          look.parts.containsKey('hints') ? findsOne : findsNothing,
        );
      }, variant: onWindows);
    }
  }
}
