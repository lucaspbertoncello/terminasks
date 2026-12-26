import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/command/command_runner_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/sound/recorded_sounds.dart';

final Day _tomorrow = Day(2026, 12, 25);

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  /// The app on 24/12/2026, with no task.
  Future<ProviderContainer> pumpApp({
    List<Override> overrides = const [],
  }) async {
    final container = await boardContainer(
      overrides: [
        soundPlayerProvider.overrideWithValue(sounds.play),
        ...overrides,
      ],
    );
    return container;
  }

  Future<void> run(ProviderContainer container, String text) {
    return container.read(commandRunnerProvider).run(text);
  }

  for (final (text, day, heard) in [
    ('dia amanhã', _tomorrow, [AppSound.navigate]),
    ('dia', Day(2026, 12, 24), <AppSound>[]),
  ]) {
    test('"$text" opens the day, which is heard only when it is '
        'another', () async {
      final container = await pumpApp();
      container.read(openDayProvider.notifier).open(Day(2026, 12, 26));
      container.read(openDayProvider.notifier).open(Day(2026, 12, 24));
      sounds.clear();

      await run(container, text);

      expect(container.read(openDayProvider), day);
      expect(container.read(statusMessageProvider), isNull);
      expect(sounds.asked, heard);
    });
  }

  for (final (text, layer) in <(String, Matcher)>[
    ('categorias', isA<CategoriesLayer>()),
    ('fixas', isA<RoutineListLayer>()),
    ('copia', isA<BackupsLayer>()),
    ('ajuda', isA<HelpLayer>()),
  ]) {
    test('"$text" opens its layer', () async {
      final container = await pumpApp();

      await run(container, text);

      expect(container.read(openLayerProvider), layer);
      expect(sounds.asked, [AppSound.open]);
    });
  }

  test('"notas" opens the panel, and closes it when it is open', () async {
    final container = await pumpApp();

    for (final isOpen in [true, false]) {
      await run(container, 'notas');
      expect(container.read(notesPanelProvider).isOpen, isOpen);
    }
  });

  for (final (text, shown, heard) in [
    ('ver agenda', AppView.agenda, [AppSound.navigate]),
    ('ver mapa', AppView.heatmap, [AppSound.navigate]),
    ('ver', AppView.values[1], [AppSound.navigate]),
    ('ver quadro', AppView.board, <AppSound>[]),
  ]) {
    test('"$text" puts the view on screen and tells it, unless it is '
        'there', () async {
      final container = await pumpApp();

      await run(container, text);

      expect(container.read(viewProvider), shown);
      expect(
        container.read(statusMessageProvider)?.text,
        heard.isEmpty ? null : 'ver: ${shown.code}',
      );
      expect(sounds.asked, heard);
    });
  }

  test('what is typed is read with the day it is and the day that is open when '
      'it runs', () async {
    final container = await pumpApp();
    final runner = container.read(commandRunnerProvider);
    container.read(todayProvider.notifier).turnTo(_tomorrow);

    await runner.run('hoje');
    expect(container.read(openDayProvider), _tomorrow);

    container.read(openDayProvider.notifier).open(Day(2027, 4, 10));
    await runner.run('dia 5');
    expect(container.read(openDayProvider), Day(2027, 4, 5));
  });

  test('a category is found as soon as it arrives', () async {
    final container = await pumpApp();
    await boardLoaded(container);
    final category = container.read(categoriesProvider).requireValue.first;

    await run(container, 'nova Regar as plantas +${category.name}');

    await pumpEventQueue();
    final columns = container.read(boardProvider).requireValue.columns;
    final task = columns.expand((column) => column.tasks).single;
    expect((task.title, task.categoryId), ('Regar as plantas', category.id));
  });

  for (final (name, categories) in <(String, Stream<List<Category>>)>[
    ('did not arrive', const Stream.empty()),
    ('failed', Stream.error(Exception('unread'))),
  ]) {
    test('when the categories $name, one that is typed is not found, and a '
        'task without it is created', () async {
      final container = await pumpApp(
        overrides: [categoriesProvider.overrideWith((_) => categories)],
      );
      await pumpEventQueue();
      StatusMessage? told() => container.read(statusMessageProvider);

      await run(container, 'nova Regar as plantas +casa');
      expect(told()?.text, 'categoria não encontrada: +casa');
      expect(told()?.kind, StatusMessageKind.failure);

      await run(container, 'nova Regar as plantas');
      expect(told()?.text, 'criada: Regar as plantas');
    });
  }
}
