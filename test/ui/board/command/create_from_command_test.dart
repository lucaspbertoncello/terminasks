import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/create_by_command_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_task.dart';

const String _created = 'criada: Regar as plantas';

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  for (final view in AppView.values) {
    // The heatmap has no card to go to.
    final chosen = view == AppView.heatmap ? null : 'new';
    test('in ${view.code}, the task is created, told and heard, and '
        '${chosen == null ? 'nothing' : 'its card'} is selected and waited '
        'for', () async {
      final scene = await createByCommandScene(view, sounds: sounds);

      await createByCommand(scene, draftOf(sampleTask()));

      expect((await scene.find('new'))?.title, 'Regar as plantas');
      expect(scene.message?.text, _created);
      expect(scene.message?.kind, StatusMessageKind.success);
      expect(scene.toasts, isEmpty);
      expect(scene.announced, [_created]);
      expect(sounds.asked, [AppSound.create]);
      expectChosen(scene, selected: chosen, arriving: chosen);
    });
  }

  test('one that is born extreme also lights up', () async {
    final scene = await createByCommandScene(AppView.board, sounds: sounds);
    final extreme = sampleTask().copyWith(priority: TaskPriority.extreme);

    await createByCommand(scene, draftOf(extreme));

    expect(sounds.asked, [AppSound.create, AppSound.ignite]);
  });

  test('nothing is told, heard or selected before the task is saved, and it '
      'takes a single turn of the queue', () async {
    final scene = await createByCommandScene(AppView.board, sounds: sounds);
    final ahead = Completer<void>();
    final queue = scene.container.read(writeQueueProvider);
    unawaited(queue.run(() => ahead.future));

    final created = createByCommand(scene, draftOf(sampleTask()));
    final after = queue.run(() async => scene.message);
    await pumpEventQueue();
    expect(scene.message, isNull);
    expect(sounds.asked, isEmpty);
    expectChosen(scene, selected: 't1', arriving: null);

    ahead.complete();
    await created.timeout(const Duration(seconds: 5));
    await after;
    expect(scene.message?.text, _created);
    expectChosen(scene, selected: 'new', arriving: 'new');
  });

  testWidgets('one that is refused is only told, for 7 s, and the selection '
      'stays', (tester) async {
    final scene = await pumpUntilDone(
      tester,
      () => createByCommandScene(AppView.board, sounds: sounds),
    );
    await pumpUntilDone(tester, () async {
      await refuseWrites(scene.database, 'tasks');
      return true;
    });

    await pumpUntilDone(tester, () async {
      await createByCommand(scene, draftOf(sampleTask()));
      return true;
    });

    const refused = 'o banco recusou a gravação; a mudança foi desfeita';
    expect(scene.message?.text, refused);
    expect(scene.message?.kind, StatusMessageKind.failure);
    expect(scene.announced, [refused]);
    expect(sounds.asked, isEmpty);
    expectChosen(scene, selected: 't1', arriving: null);
    await tester.pump(const Duration(milliseconds: 6999));
    expect(scene.message, isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.message, isNull);
  });
}
