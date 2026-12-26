import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/agenda/resize/agenda_resize_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/shell/app_mode_provider.dart';
import 'package:terminasks/ui/shell/dragging_provider.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/database/board_container.dart';
import '../../support/fakes/fake_settings_repository.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  test('something is dragged while a card is out of its place', () async {
    final container = await boardContainer();
    expect(container.read(draggingProvider), isFalse);

    final card = container.read(cardDragProvider.notifier)
      ..start(
        sampleTask(),
        from: Rect.zero,
        pointer: Offset.zero,
        isNarrow: false,
        place: 0,
      );
    expect(container.read(draggingProvider), isTrue);

    card
      ..cancel()
      ..end();
    expect(container.read(draggingProvider), isFalse);
  });

  test('something is dragged while a block of the agenda is, and the view '
      'stays', () async {
    final container = await boardContainer();
    final block = container.read(agendaDragProvider.notifier)
      ..start(
        sampleTask(),
        from: (start: 540, end: 600),
        day: Day(2026, 12, 24),
        isStretching: false,
      );
    expect(container.read(draggingProvider), isTrue);
    final views = container.read(viewActionsProvider)..show(AppView.agenda);
    expect(container.read(viewProvider), AppView.board);

    block.cancel();
    expect(container.read(draggingProvider), isFalse);
    views.show(AppView.agenda);
    expect(container.read(viewProvider), AppView.agenda);
  });

  test('so it is while the hours or the days of the agenda are dragged', () {
    final container = ProviderContainer.test(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
      ],
    );

    final resize = container.read(agendaResizeProvider.notifier)..start();
    expect(container.read(draggingProvider), isTrue);
    expect(container.read(appModeProvider), AppMode.normal);

    resize.end(hasChanged: false);
    expect(container.read(draggingProvider), isFalse);
  });
}
