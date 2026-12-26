import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/database/board_with_settings.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  test('show changes the view and saves its code, and the one on screen tells '
      'no one', () async {
    final (container, settings) = await boardWithSettings();
    final told = <AppView>[];
    container.listen(viewProvider, (_, view) => told.add(view));

    container.read(viewActionsProvider)
      ..show(AppView.board)
      ..show(AppView.agenda)
      ..show(AppView.agenda)
      ..show(AppView.board);
    await pumpEventQueue();

    expect(told, [AppView.agenda, AppView.board]);
    expect(settings.written, [
      (SettingKey.view, 'agenda'),
      (SettingKey.view, 'status'),
    ]);
  });

  test('step goes around the views, in both directions', () async {
    final (container, _) = await boardWithSettings();
    final views = container.read(viewActionsProvider);
    AppView step({required bool isForward}) {
      views.step(isForward: isForward);
      return container.read(viewProvider);
    }

    expect(step(isForward: true), AppView.agenda);
    expect(step(isForward: true), AppView.heatmap);
    expect(step(isForward: true), AppView.board);
    expect(step(isForward: false), AppView.heatmap);
    expect(step(isForward: false), AppView.agenda);
    expect(step(isForward: false), AppView.board);
  });

  test('another view leaves nothing selected, no list of a filter and no '
      'question open', () async {
    final (container, _) = await boardWithSettings();
    container.read(selectedTaskProvider.notifier).select('t1');
    container
        .read(openLayerProvider.notifier)
        .open(DeleteQuestionLayer(sampleTask()));
    container.read(openFacetProvider.notifier).open(FilterFacet.status);

    container.read(viewActionsProvider).show(AppView.agenda);

    expect(container.read(selectedTaskProvider), isNull);
    expect(container.read(openFacetProvider), isNull);
    expect(container.read(openLayerProvider), isNull);
  });

  test('the view that is on screen leaves everything as it is', () async {
    final (container, settings) = await boardWithSettings();
    container.read(selectedTaskProvider.notifier).select('t1');
    container.read(openFacetProvider.notifier).open(FilterFacet.status);

    container.read(viewActionsProvider).show(AppView.board);
    await pumpEventQueue();

    expect(container.read(selectedTaskProvider), 't1');
    expect(container.read(openFacetProvider), isNotNull);
    expect(container.read(statusMessageProvider), isNull);
    expect(settings.written, isEmpty);
  });

  test('another view is heard, and neither the one on screen nor one that '
      'something holds', () async {
    final sounds = RecordedSounds();
    final (container, _) = await boardWithSettings(playSound: sounds.play);
    final views = container.read(viewActionsProvider);
    final layers = container.read(openLayerProvider.notifier);

    views.show(AppView.board);
    expect(sounds.asked, isEmpty);
    layers.open(const HelpLayer());
    views.show(AppView.agenda);
    expect(sounds.asked, [AppSound.open]);
    layers.finish();
    sounds.clear();

    views.show(AppView.agenda);
    expect(sounds.asked, [AppSound.navigate]);
  });

  test('what was under way ends before the view changes, and only then it is '
      'heard and told', () async {
    final steps = <String>[];
    final (container, _) = await boardWithSettings(
      playSound: (sound) => steps.add(sound.name),
    );
    container.read(selectedTaskProvider.notifier).select('t1');
    container
      ..listen(selectedTaskProvider, (_, id) => steps.add('selected $id'))
      ..listen(viewProvider, (_, view) => steps.add(view.name))
      ..listen(statusMessageProvider, (_, message) {
        steps.add('${message?.text}');
      });

    container.read(viewActionsProvider).show(AppView.agenda);

    expect(steps, ['selected null', 'agenda', 'navigate', 'ver: agenda']);
  });
}
