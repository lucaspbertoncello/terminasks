import 'package:flutter_test/flutter_test.dart';

import '../../pump/pump_board.dart';
import '../moment_acts.dart';
import '../recorded_sounds.dart';
import '../test_moments.dart';

/// The moments of the group `sound`: the key that turns it on and off.
final MomentSteps soundSteps = {
  'soundOff': MomentStep(press('m')),
  'soundOn': MomentStep(press('m'), open: _openSilent),
  'silent': MomentStep(inOrder([press('j'), press('x')]), open: _openSilent),
};

/// The app of `openToday`, with the sound off.
Future<void> _openSilent(WidgetTester tester, RecordedSounds sounds) {
  return pumpBoard(tester, 'board', playSound: sounds.play, isSoundOn: false);
}
