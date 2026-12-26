import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/board/categories/category_actions.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/database/category_scene.dart';
import '../../../support/database/form_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/sound/recorded_sounds.dart';

typedef _Act = Future<Object?> Function(CategoryActions actions);

final Map<AppSound, _Act> _changes = {
  AppSound.create: (actions) => actions.create('Jardim'),
  AppSound.save: (actions) => actions.rename('sau', 'Corpo'),
  AppSound.tick: (actions) => actions.recolor('sau', CategoryColor.red),
  AppSound.delete: (actions) => actions.delete('sau'),
};

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  for (final MapEntry(key: sound, value: act) in _changes.entries) {
    test('$sound is heard once, after its change is saved', () async {
      final scene = await categoryScene(playSound: sounds.play);
      final ahead = Completer<void>();
      unawaited(
        scene.container.read(writeQueueProvider).run(() => ahead.future),
      );

      final done = act(categoryActions(scene));
      await pumpEventQueue();
      expect(sounds.asked, isEmpty);
      ahead.complete();
      await done;

      expect(sounds.asked, [sound]);
    });

    test('$sound is not heard when the database refuses its change', () async {
      final scene = await categoryScene(playSound: sounds.play);
      await refuseWrites(scene.database, 'categories');

      await act(categoryActions(scene));

      expect(scene.message, isNotNull);
      expect(sounds.asked, isEmpty);
    });
  }

  test('the same name and the same color are not heard', () async {
    final scene = await categoryScene(playSound: sounds.play);
    final actions = categoryActions(scene);

    await actions.rename('sau', ' Saúde ');
    await actions.recolor('sau', CategoryColor.green);

    expect(sounds.asked, isEmpty);
  });

  test('a category that is created in the form is heard too', () async {
    final scene = await FormScene.of(
      [],
      overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
    );

    await scene.form.createCategory('Jardim');

    expect(sounds.asked, [AppSound.create]);
  });
}
