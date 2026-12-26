import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/look/look_differences.dart';
import '../../support/look/today_look.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_command_app.dart';
import '../../support/pump/pump_command_line.dart';

// What was run before each state of `command_look.json` that has no line.
const Map<String, String> _typed = {
  'commandError': 'zz',
  'commandDone': 'nova Ligar para o contador',
};

void main() {
  for (final tone in Tone.values) {
    for (final MapEntry(key: state, value: text) in _typed.entries) {
      testWidgets('after ":$text", the status bar is the one of today, in '
          '${tone.code}', (tester) async {
        await pumpCommandApp(tester, tone: tone);

        await runCommand(tester, text);

        expect(commandLine, findsNothing);
        final differences = await lookDifferences(
          tester,
          TodayLook.read(state, file: 'command_look.json'),
          tone: tone,
          covers: (_) => true,
        );
        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }
}
