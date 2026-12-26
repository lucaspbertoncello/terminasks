import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/drag/start_drag.dart';
import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  late RecordedSounds sounds;
  late CardDragNotifier drag;

  setUp(() {
    sounds = RecordedSounds();
    final container = ProviderContainer.test(
      overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
    );
    drag = container.read(cardDragProvider.notifier);
    takeInDrag(drag);
  });

  test('a card is heard as it is lifted, and not again while it is in the '
      'hand', () {
    takeInDrag(drag, id: 't2');
    drag
      ..aimAt(TaskStatus.done, 0)
      ..end();

    expect(sounds.asked, [AppSound.pickUp]);
  });

  for (final (name, letGo) in <(String, void Function())>[
    (
      'dropped in another place of its column',
      () => drag
        ..aimAt(TaskStatus.todo, 0)
        ..drop(),
    ),
    (
      'given up over another column',
      () => drag
        ..aimAt(TaskStatus.done, 0)
        ..cancel(),
    ),
  ]) {
    test('a card that is $name is heard once, when its copy lands, whatever '
        'the database says', () {
      letGo();
      expect(sounds.asked, [AppSound.pickUp]);

      // With motion reduced, or as the window hides, it is told twice.
      drag
        ..end()
        ..end()
        ..answer(null, isRefused: true);

      expect(sounds.asked, [AppSound.pickUp, AppSound.drop]);
    });
  }

  test('one that is dropped in another column is for the stage to play', () {
    drag
      ..aimAt(TaskStatus.done, 0)
      ..drop()
      ..end()
      ..answer(
        sampleTask().copyWith(status: TaskStatus.done),
        isRefused: false,
      );
    expect(sounds.asked, [AppSound.pickUp]);

    takeInDrag(drag);
    drag
      ..drop()
      ..end();
    expect(sounds.asked, [AppSound.pickUp, AppSound.pickUp, AppSound.drop]);
  });

  test('one that is in the hand as the board leaves is not heard again', () {
    drag.forget();

    expect(sounds.asked, [AppSound.pickUp]);
  });
}
