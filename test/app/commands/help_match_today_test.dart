import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/input/press_character.dart';
import '../../support/look/command_states.dart';
import '../../support/look/look_differences.dart';
import '../../support/look/today_look.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_command_app.dart';
import '../../support/pump/pump_layers.dart';

const Map<String, String> _except = {
  'help/scrollbar':
      'today measures it with the border of the box, and here it stays inside '
      'it: help_scrollbar_test.dart checks its place and its pixels',
};

void main() {
  for (final tone in Tone.values) {
    testWidgets('$helpState, reached by its key, is all as today, in '
        '${tone.code}', (tester) async {
      final look = TodayLook.read(helpState, file: 'command_look.json');
      await pumpCommandApp(tester, tone: tone, physicalSize: look.window);

      await pressCharacter(tester, '?');
      await settleLayer(tester);

      final differences = await lookDifferences(
        tester,
        look,
        tone: tone,
        covers: allBut(look, _except),
        // A row cannot be read from these: the dash of the title has no foot to
        // stand on one, and the bottom of the box cuts the rows under the
        // letters of the line.
        lettersDownOf: (path) =>
            const {'help/title', 'help/line:19/text'}.contains(path) ? null : 0,
      );
      expect(differences, isEmpty);
    }, variant: onWindows);
  }
}
