import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/shell/app_mode_provider.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';

import '../../support/tasks/sample_task.dart';

void main() {
  test('the mode follows what is open over the board', () {
    final container = ProviderContainer.test();
    final layers = container.read(openLayerProvider.notifier);
    AppMode mode() => container.read(appModeProvider);
    expect(mode(), AppMode.normal);

    layers.open(const TaskFormLayer(NewTaskTarget()));
    expect(mode(), AppMode.insert);
    layers.open(const HelpLayer());
    expect(mode(), AppMode.help);
    layers.open(const CategoriesLayer());
    expect(mode(), AppMode.insert);
    layers.open(const RoutineListLayer());
    expect(mode(), AppMode.insert);
    layers.open(const BackupsLayer());
    expect(mode(), AppMode.insert);
    layers.open(const CommandLineLayer());
    expect(mode(), AppMode.command);
    layers.open(const MonthCalendarLayer());
    expect(mode(), AppMode.normal);
    layers.open(DeleteQuestionLayer(sampleTask()));
    expect(mode(), AppMode.normal);
    layers.close();
    expect(mode(), AppMode.normal);
  });

  test('with the notes open it is INSERIR, and only the help and the '
      'command line matter more', () {
    final container = ProviderContainer.test();
    final layers = container.read(openLayerProvider.notifier);
    final notes = container.read(notesPanelProvider.notifier);
    AppMode mode() => container.read(appModeProvider);

    notes.open();
    expect(mode(), AppMode.insert);
    layers.open(const MonthCalendarLayer());
    expect(mode(), AppMode.insert);
    layers.open(DeleteQuestionLayer(sampleTask()));
    expect(mode(), AppMode.insert);
    layers.open(const TaskFormLayer(NewTaskTarget()));
    expect(mode(), AppMode.insert);
    layers.open(const HelpLayer());
    expect(mode(), AppMode.help);
    layers.open(const CommandLineLayer());
    expect(mode(), AppMode.command);
    layers.close();
    expect(mode(), AppMode.insert);
    notes.close();
    expect(mode(), AppMode.normal);
  });

  test('while a card is dragged that is the mode, whatever opens', () {
    final container = ProviderContainer.test();
    AppMode mode() => container.read(appModeProvider);
    final drag = container.read(cardDragProvider.notifier)
      ..start(
        sampleTask(),
        from: Rect.zero,
        pointer: Offset.zero,
        isNarrow: false,
        place: 0,
      );
    expect(mode(), AppMode.move);

    container.read(openLayerProvider.notifier).open(const HelpLayer());
    expect(mode(), AppMode.move);
    drag
      ..cancel()
      ..end();
    expect(mode(), AppMode.help);
  });

  test('while a block of the agenda is moved or stretched it is the same', () {
    final container = ProviderContainer.test(
      overrides: [initialTodayProvider.overrideWithValue(Day(2026, 12, 24))],
    );
    AppMode mode() => container.read(appModeProvider);
    container.read(notesPanelProvider.notifier).open();
    expect(mode(), AppMode.insert);

    final drag = container.read(agendaDragProvider.notifier)
      ..start(
        sampleTask(),
        from: (start: 540, end: 600),
        day: Day(2026, 12, 24),
        isStretching: true,
      );
    expect(mode(), AppMode.move);
    drag.cancel();
    expect(mode(), AppMode.insert);
  });

  test('the modes are named as the status bar shows them', () {
    expect(
      [for (final mode in AppMode.values) mode.label],
      ['NORMAL', 'INSERIR', 'AJUDA', 'MOVER', 'COMANDO'],
    );
  });
}
