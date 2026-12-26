import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  test('one layer at a time: another takes its place, and closing leaves '
      'none', () {
    final container = ProviderContainer.test();
    final layers = container.read(openLayerProvider.notifier);
    expect(container.read(openLayerProvider), isNull);

    layers.open(const TaskFormLayer(NewTaskTarget()));
    expect(
      container.read(openLayerProvider),
      isA<TaskFormLayer>().having(
        (form) => form.target,
        'target',
        const NewTaskTarget(),
      ),
    );

    layers.open(const TaskFormLayer(TaskTarget('t1')));
    expect(
      container.read(openLayerProvider),
      isA<TaskFormLayer>().having(
        (form) => form.target,
        'target',
        const TaskTarget('t1'),
      ),
    );

    layers.close();
    expect(container.read(openLayerProvider), isNull);
  });

  test('opening one closes the list of a filter', () {
    final container = ProviderContainer.test();
    container.read(openFacetProvider.notifier).open(FilterFacet.priority);

    container.read(openLayerProvider.notifier).open(const HelpLayer());

    expect(container.read(openFacetProvider), isNull);
  });

  group('sounds', () {
    late RecordedSounds sounds;
    late OpenLayerNotifier layers;

    setUp(() {
      sounds = RecordedSounds();
      layers = ProviderContainer.test(
        overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
      ).read(openLayerProvider.notifier);
    });

    for (final layer in [
      const TaskFormLayer(NewTaskTarget()),
      const HelpLayer(),
      const CommandLineLayer(),
      DeleteQuestionLayer(sampleTask()),
    ]) {
      test('${layer.runtimeType} opens and closes aloud, and is silent once '
          'it did what it was for', () {
        layers.open(layer);
        expect(sounds.asked, [AppSound.open]);
        layers.close();
        expect(sounds.asked, [AppSound.open, AppSound.close]);

        layers.open(layer);
        sounds.clear();
        layers.finish();
        expect(layers.state, isNull);
        expect(sounds.asked, isEmpty);
      });
    }

    test('the calendar of the month opens and closes in silence', () {
      layers
        ..open(const MonthCalendarLayer())
        ..close();

      expect(sounds.asked, isEmpty);
    });

    test('with nothing open, there is nothing to close', () {
      layers
        ..close()
        ..finish();

      expect(sounds.asked, isEmpty);
    });
  });
}
