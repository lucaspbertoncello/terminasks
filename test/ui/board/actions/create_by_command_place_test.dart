import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../../support/database/create_by_command_scene.dart';
import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_task.dart';

const String _created = 'criada: Regar as plantas';

final Day _today = Day(2026, 12, 24);
final Day _yesterday = Day(2026, 12, 23);
final Day _tomorrow = Day(2026, 12, 25);

final BoardFilter _onlyDone = BoardFilter.empty.toggled(
  FilterFacet.status,
  'done',
);

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  test('one that the filter leaves out of the board is told as such, and '
      'nothing is selected', () async {
    final scene = await createByCommandScene(
      AppView.board,
      sounds: sounds,
      filter: _onlyDone,
    );

    await scene.actions.createByCommand(draftOf(sampleTask()));

    expect(scene.message?.text, 'criada, mas fora do filtro de agora');
    expect(scene.announced, hasLength(1));
    expect(sounds.asked, [AppSound.create]);
    expectChosen(scene, selected: null, arriving: null);
  });

  test('one of another day is told with its day, also when the filter would '
      'leave it out', () async {
    final scene = await createByCommandScene(
      AppView.board,
      sounds: sounds,
      filter: _onlyDone,
    );

    await scene.actions.createByCommand(draftOf(sampleTask(), day: _tomorrow));

    expect(scene.message?.text, _created);
    expect(scene.toasts, ['tarefa marcada para sex, 25 de dezembro']);
    expectChosen(scene, selected: null, arriving: null);
  });

  test('when the day turns before it is saved, it goes to the late ones of the '
      'new day, and nothing is selected', () async {
    final scene = await createByCommandScene(AppView.board, sounds: sounds);
    final turned = scene.actions.rollOver(_tomorrow);
    final created = scene.actions.createByCommand(draftOf(sampleTask()));

    await turned;
    await created;

    final task = await scene.find('new');
    expect((task?.day, task?.lateFromDay), (_tomorrow, _today));
    expect(scene.message?.text, _created);
    expect(scene.toasts, contains('tarefa marcada para sex, 25 de dezembro'));
    expectChosen(scene, selected: null, arriving: null);
  });

  test(
    'the agenda has no filter: there the task is told and selected',
    () async {
      final scene = await createByCommandScene(
        AppView.agenda,
        sounds: sounds,
        filter: _onlyDone,
      );

      await scene.actions.createByCommand(draftOf(sampleTask()));

      expect(scene.message?.text, _created);
      expectChosen(scene, selected: 'new', arriving: 'new');
    },
  );

  for (final (view, selected) in [
    (AppView.board, null),
    (AppView.agenda, 'new'),
  ]) {
    test(
      'in ${view.code}, one for a day that is gone tells also where it went, '
      'and ${selected == null ? 'nothing' : 'it'} is selected',
      () async {
        final scene = await createByCommandScene(view, sounds: sounds);
        scene.container.read(openDayProvider.notifier).open(_yesterday);
        sounds.clear();

        await scene.actions.createByCommand(
          draftOf(sampleTask(), day: _yesterday),
        );

        expect((await scene.find('new'))?.lateFromDay, _yesterday);
        expect(scene.toasts, ['tarefa marcada para qui, 24 de dezembro']);
        expect(scene.container.read(dayPulseProvider), (count: 1, day: _today));
        expect(scene.message?.text, _created);
        expect(sounds.asked, [AppSound.create]);
        expectChosen(scene, selected: selected, arriving: selected);
      },
    );
  }

  for (final (name, go, selected)
      in <(String, void Function(ProviderContainer), String?)>[
        (
          'opened another day',
          (it) => it.read(openDayProvider.notifier).open(_yesterday),
          't1',
        ),
        (
          'went to another view',
          (it) => it.read(viewProvider.notifier).show(AppView.agenda),
          null,
        ),
        (
          'chose another card',
          (it) => it.read(selectedTaskProvider.notifier).select('t2'),
          't2',
        ),
      ]) {
    test('who $name before the task was saved stays there', () async {
      final scene = await createByCommandScene(AppView.board, sounds: sounds);
      final created = scene.actions.createByCommand(draftOf(sampleTask()));

      go(scene.container);
      await created;

      expectChosen(scene, selected: selected, arriving: null);
      expect(scene.message?.text, _created);
    });
  }
}
