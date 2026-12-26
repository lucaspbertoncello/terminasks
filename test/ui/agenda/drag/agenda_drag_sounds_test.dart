import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/drag/agenda_drag_scene.dart';
import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);

Future<(AgendaDragScene, RecordedSounds)> _taken() async {
  final sounds = RecordedSounds();
  final scene = await AgendaDragScene.taken(
    overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
  );
  return (scene, sounds);
}

void main() {
  test('a block is heard as it is lifted, once', () async {
    final (scene, sounds) = await _taken();

    scene.take(sampleTask(id: 't2'));

    expect(sounds.asked, [AppSound.pickUp]);
  });

  for (final (name, hour) in [('jumps', 11), ('stays', 9)]) {
    test('the movement that took it is not heard when it $name, and each jump '
        'after it is, once', () async {
      final (scene, sounds) = await _taken();

      scene.notifier.aimAt(_today, hoursFrom(hour, hour + 1));
      expect(sounds.asked, [AppSound.pickUp]);

      scene.notifier
        ..aimAt(_today, hoursFrom(13, 14))
        ..aimAt(_today, hoursFrom(13, 14))
        ..aimAt(_friday, hoursFrom(13, 14));

      expect(sounds.asked, [AppSound.pickUp, AppSound.tick, AppSound.tick]);
    });
  }

  test('dropped somewhere else, it is heard at once, before the database '
      'answers, and never again', () async {
    final (scene, sounds) = await _taken();
    scene.notifier.aimAt(_friday, hoursFrom(11, 12));

    final dropped = scene.notifier.drop();
    expect(sounds.asked, [AppSound.pickUp, AppSound.drop]);

    scene.notifier
      ..aimAt(_today, hoursFrom(20, 21))
      ..cancel();
    await scene.answer(null);
    await dropped;
    expect(sounds.asked, [AppSound.pickUp, AppSound.drop]);
  });

  test('dropped where it was, it is heard too', () async {
    final (scene, sounds) = await _taken();

    await scene.notifier.drop();

    expect(sounds.asked, [AppSound.pickUp, AppSound.drop]);
  });

  test('given up, it is heard once, and with nothing in the hand nothing '
      'is', () async {
    final (scene, sounds) = await _taken();

    scene.notifier
      ..cancel()
      ..cancel();
    await scene.notifier.drop();

    expect(sounds.asked, [AppSound.pickUp, AppSound.drop]);
  });

  test('a week that opens takes it away in silence', () async {
    final (scene, sounds) = await _taken();
    sounds.clear();

    scene.container.read(openDayProvider.notifier).open(Day(2026, 12, 31));

    expect(scene.drag, isNull);
    expect(sounds.asked, [AppSound.navigate]);
  });
}
