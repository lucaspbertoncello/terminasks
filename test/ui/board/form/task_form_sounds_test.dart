import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/database/routine_form_scene.dart';
import '../../../support/sound/recorded_sounds.dart';

typedef _Request = Future<Object> Function(TaskFormNotifier form);

/// What the form of a day of a fixed task asks, and the table that it changes.
final List<(String, String, _Request)> _requests = [
  ('save', 'routines', (form) => form.save()),
  ('saveOnlyThisDay', 'tasks', (form) => form.saveOnlyThisDay()),
  ('delete', 'tasks', (form) => form.delete()),
  ('stopRepeating', 'routines', (form) => form.stopRepeating()),
];

void main() {
  late RecordedSounds sounds;
  late List<Override> overrides;

  setUp(() {
    sounds = RecordedSounds();
    overrides = [soundPlayerProvider.overrideWithValue(sounds.play)];
  });

  /// The form of a day of a fixed task, over a database that refuses to change
  /// [table].
  Future<FormScene> openRefused(String table) async {
    final scene = await routineFormScene(overrides: overrides);
    await refuseWrites(scene.board.database, table);
    return scene;
  }

  test('a title that is missing is heard each time', () async {
    final scene = await FormScene.of([], overrides: overrides);

    expect(await scene.form.save(), TaskFormOutcome.titleMissing);
    expect(sounds.asked, [AppSound.error]);
    await scene.form.save();

    expect(sounds.asked, [AppSound.error, AppSound.error]);
  });

  test('the days that are missing are heard only by their message, which the '
      'form does not play', () async {
    final scene = await FormScene.of([], overrides: overrides);
    scene.form
      ..chooseRepetition(RepetitionKind.chosen)
      ..toggleWeekday(DateTime.thursday);
    expect(await scene.form.save(), TaskFormOutcome.titleMissing);
    expect(sounds.asked, [AppSound.error]);
    sounds.clear();

    scene.form.setTitle('Podar');
    expect(await scene.form.save(), TaskFormOutcome.daysMissing);

    expect(scene.board.message, isNotNull);
    expect(sounds.asked, isEmpty);
  });

  for (final (name, table, ask) in _requests) {
    test('a $name that is refused is a single error in the form, also asked '
        'twice, and none once the form closed', () async {
      final open = await openRefused(table);

      await Future.wait([ask(open.form), ask(open.form)]);
      expect(open.state.failure, isNotNull);
      expect(open.board.message, isNull);
      expect(sounds.asked, [AppSound.error]);
      sounds.clear();

      final closed = await openRefused(table);
      await closed.closeDuring(() => ask(closed.form));
      expect(closed.board.message, isNotNull);
      expect(sounds.asked, isEmpty);
    });
  }
}
