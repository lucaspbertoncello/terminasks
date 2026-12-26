import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/database/board_with_settings.dart';
import '../../support/fakes/fake_day_turn.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  for (final layer in [
    const TaskFormLayer(NewTaskTarget()),
    const HelpLayer(),
  ]) {
    test('under ${layer.runtimeType}, neither show nor step does '
        'anything', () async {
      final (container, settings) = await boardWithSettings();
      container.read(selectedTaskProvider.notifier).select('t1');
      container.read(openLayerProvider.notifier).open(layer);

      final views = container.read(viewActionsProvider);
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
    final (container, _) = await boardWithSettings();
    final drag = container.read(cardDragProvider.notifier)
      ..start(
        sampleTask(),
        from: Rect.zero,
        pointer: Offset.zero,
        isNarrow: false,
        place: 0,
      );
    final views = container.read(viewActionsProvider)..show(AppView.agenda);
    expect(container.read(viewProvider), AppView.board);

    drag
      ..cancel()
      ..end();
    views.show(AppView.agenda);
    expect(container.read(viewProvider), AppView.agenda);
  });

  test('the day that turns holds the view until it ends', () async {
    final (container, _) = await boardWithSettings(
      overrides: [dayTurningProvider.overrideWith(FakeDayTurn.new)],
    );
    final views = container.read(viewActionsProvider)..show(AppView.agenda);
    expect(container.read(viewProvider), AppView.board);

    endDayTurn(container);
    views.show(AppView.agenda);
    expect(container.read(viewProvider), AppView.agenda);
  });

  test('the calendar does not hold the view, and stays open', () async {
    final (container, _) = await boardWithSettings();
    const calendar = MonthCalendarLayer();
    container.read(openLayerProvider.notifier).open(calendar);

    container.read(viewActionsProvider).show(AppView.agenda);

    expect(container.read(viewProvider), AppView.agenda);
    expect(container.read(openLayerProvider), calendar);
  });
}
