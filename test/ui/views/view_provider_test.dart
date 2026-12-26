import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/database/board_container.dart';
import '../../support/fakes/fake_settings_repository.dart';
import '../../support/sound/play_nothing.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/tasks/sample_task.dart';

/// The providers of the app on the board, with one task, and what is saved. The
/// sounds go to [playSound].
Future<(ProviderContainer, FakeSettingsRepository)> _onBoard({
  SoundPlayer playSound = playNothing,
}) async {
  final settings = FakeSettingsRepository();
  final container = await boardContainer(
    tasks: [sampleTask()],
    overrides: [
      settingsRepositoryProvider.overrideWithValue(settings),
      soundPlayerProvider.overrideWithValue(playSound),
    ],
  );
  await boardLoaded(container);
  return (container, settings);
}

void main() {
  test('the app opens on the board', () {
    expect(ProviderContainer.test().read(viewProvider), AppView.board);
  });

  test('the app opens on the view that the startup gives', () {
    final container = ProviderContainer.test(
      overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
    );

    expect(container.read(viewProvider), AppView.agenda);
  });

  test('show changes the view and saves its code, and the one on screen tells '
      'no one', () async {
    final (container, settings) = await _onBoard();
    final told = <AppView>[];
    container.listen(viewProvider, (_, view) => told.add(view));

    container.read(viewProvider.notifier)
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
    final (container, _) = await _onBoard();
    final views = container.read(viewProvider.notifier);
    AppView step({required bool isForward}) {
      views.step(isForward: isForward);
      return container.read(viewProvider);
    }

    expect(step(isForward: true), AppView.agenda);
    expect(step(isForward: true), AppView.board);
    expect(step(isForward: false), AppView.agenda);
    expect(step(isForward: false), AppView.board);
  });

  test('another view leaves nothing selected, no list of a filter and no '
      'question open', () async {
    final (container, _) = await _onBoard();
    container.read(selectedTaskProvider.notifier).select('t1');
    container
        .read(openLayerProvider.notifier)
        .open(DeleteQuestionLayer(sampleTask()));
    container.read(openFacetProvider.notifier).open(FilterFacet.status);

    container.read(viewProvider.notifier).show(AppView.agenda);

    expect(container.read(selectedTaskProvider), isNull);
    expect(container.read(openFacetProvider), isNull);
    expect(container.read(openLayerProvider), isNull);
  });

  test('the view that is on screen leaves everything as it is', () async {
    final (container, settings) = await _onBoard();
    container.read(selectedTaskProvider.notifier).select('t1');
    container.read(openFacetProvider.notifier).open(FilterFacet.status);

    container.read(viewProvider.notifier).show(AppView.board);
    await pumpEventQueue();

    expect(container.read(selectedTaskProvider), 't1');
    expect(container.read(openFacetProvider), isNotNull);
    expect(container.read(statusMessageProvider), isNull);
    expect(settings.written, isEmpty);
  });

  for (final layer in [
    const TaskFormLayer(NewTaskTarget()),
    const HelpLayer(),
  ]) {
    test('under ${layer.runtimeType}, neither show nor step does '
        'anything', () async {
      final (container, settings) = await _onBoard();
      container.read(selectedTaskProvider.notifier).select('t1');
      container.read(openLayerProvider.notifier).open(layer);

      final views = container.read(viewProvider.notifier);
      views.show(AppView.agenda);
      expect(container.read(viewProvider), AppView.board);
      views.step(isForward: true);
      expect(container.read(viewProvider), AppView.board);
      await pumpEventQueue();

      expect(container.read(selectedTaskProvider), 't1');
      expect(container.read(openLayerProvider), layer);
      expect(container.read(statusMessageProvider), isNull);
      expect(settings.written, isEmpty);
    });
  }

  test('a card in the hand holds the view until it is back', () async {
    final (container, _) = await _onBoard();
    final drag = container.read(cardDragProvider.notifier)
      ..start(
        sampleTask(),
        from: Rect.zero,
        pointer: Offset.zero,
        isNarrow: false,
        place: 0,
      );
    final views = container.read(viewProvider.notifier)..show(AppView.agenda);
    expect(container.read(viewProvider), AppView.board);

    drag
      ..cancel()
      ..end();
    views.show(AppView.agenda);
    expect(container.read(viewProvider), AppView.agenda);
  });

  test('the calendar does not hold the view, and stays open', () async {
    final (container, _) = await _onBoard();
    const calendar = MonthCalendarLayer();
    container.read(openLayerProvider.notifier).open(calendar);

    container.read(viewProvider.notifier).show(AppView.agenda);

    expect(container.read(viewProvider), AppView.agenda);
    expect(container.read(openLayerProvider), calendar);
  });

  test('another view is heard, and neither the one on screen nor one that '
      'something holds', () async {
    final sounds = RecordedSounds();
    final (container, _) = await _onBoard(playSound: sounds.play);
    final views = container.read(viewProvider.notifier);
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
}
