import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/sample_task.dart';

void _take(CardDragNotifier drag, {String id = 't1'}) {
  drag.start(
    sampleTask(id: id),
    from: const Rect.fromLTWH(100, 200, 400, 100),
    pointer: const Offset(150, 230),
    isNarrow: false,
    place: 2,
  );
}

void main() {
  late RecordedSounds sounds;
  late CardDragNotifier drag;

  setUp(() {
    sounds = RecordedSounds();
    final container = ProviderContainer.test(
      overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
    );
    drag = container.read(cardDragProvider.notifier);
    _take(drag);
  });

  test('a card is heard as it is lifted, and not again while it is in the '
      'hand', () {
    _take(drag, id: 't2');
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
        ..answer(null);

      expect(sounds.asked, [AppSound.pickUp, AppSound.drop]);
    });
  }

  test('one that is dropped in another column is for the stage to play', () {
    drag
      ..aimAt(TaskStatus.done, 0)
      ..drop()
      ..end()
      ..answer(sampleTask().copyWith(status: TaskStatus.done));
    expect(sounds.asked, [AppSound.pickUp]);

    _take(drag);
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
