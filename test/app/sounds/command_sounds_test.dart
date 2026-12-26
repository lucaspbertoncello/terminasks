import 'package:flutter_test/flutter_test.dart';

import '../../support/sound/sound_moments.dart';
import '../../support/sound/steps/command_steps.dart';
import '../../support/sound/test_moments.dart';

// The panel of the notes is still silent, also by its key: its own sounds, and
// this moment with them, are of another change.
const Set<String> _notYetHeard = {'commandNotes'};

void main() {
  testMomentsInARow('command', commandStepsInARow);
  testMoments('command', commandSteps);

  test('every moment of the command line that was measured is compared', () {
    final compared = [
      ...commandStepsInARow.keys,
      ...commandSteps.keys,
      ..._notYetHeard,
    ];

    expect(compared, unorderedEquals(soundMoments('command').keys));
  });
}
