import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import 'sound_moments.dart';

void main() {
  test('gives the sounds of each moment in the order in which they play', () {
    final board = soundMoments('board');

    expect(board, hasLength(49));
    expect(board['completeExtreme'], [
      AppSound.fly,
      AppSound.complete,
      AppSound.blowOut,
    ]);
    expect(board['editWithoutCard'], isEmpty);
  });

  test('refuses a group that was not measured', () {
    expect(() => soundMoments('boards'), throwsArgumentError);
  });
}
