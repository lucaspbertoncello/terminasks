import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';

import '../../../support/look/look_differences.dart';
import '../../../support/pump/pump_notes_list.dart';

const String _cutByTheDate = 'note:recipes/name';

void main() {
  for (final tone in Tone.values) {
    for (final (state, prompt) in const [
      ('askNote', AskingAboutNote('paint')),
      ('askFolderEmpty', AskingAboutFolder('archive')),
    ]) {
      testWidgets('is as today in $state, in ${tone.code}', (tester) async {
        final look = await pumpNotesLook(
          tester,
          state,
          tone: tone,
          prompt: prompt,
        );

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => isOfList(path) && path != _cutByTheDate,
        );

        expect(differences, isEmpty);
      });
    }
  }
}
