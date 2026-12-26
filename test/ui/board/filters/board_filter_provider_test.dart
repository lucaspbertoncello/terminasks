import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/fakes/fake_settings_repository.dart';
import '../../../support/sound/play_nothing.dart';
import '../../../support/sound/recorded_sounds.dart';

final BoardFilter _done = BoardFilter.empty.toggled(FilterFacet.status, 'done');
final BoardFilter _doneAndHigh = _done.toggled(FilterFacet.priority, '3');

ProviderContainer _containerWith(
  SettingsRepository settings, {
  BoardFilter filter = BoardFilter.empty,
  SoundPlayer playSound = playNothing,
}) {
  return ProviderContainer.test(
    overrides: [
      initialFilterProvider.overrideWithValue(filter),
      categoriesProvider.overrideWith((ref) => Stream.value(<Category>[])),
      settingsRepositoryProvider.overrideWithValue(settings),
      soundPlayerProvider.overrideWithValue(playSound),
    ],
  );
}

void main() {
  test('starts with the filter of the startup', () {
    final container = _containerWith(FakeSettingsRepository(), filter: _done);

    expect(container.read(boardFilterProvider), _done);
  });

  for (final (name, change, expected) in [
    (
      'toggle',
      (BoardFilterNotifier filter) => filter.toggle(FilterFacet.shift, 'any'),
      _doneAndHigh.toggled(FilterFacet.shift, 'any'),
    ),
    (
      'clear',
      (BoardFilterNotifier filter) => filter.clear(FilterFacet.status),
      BoardFilter.empty.toggled(FilterFacet.priority, '3'),
    ),
    (
      'clearAll',
      (BoardFilterNotifier filter) => filter.clearAll(),
      BoardFilter.empty,
    ),
  ]) {
    test('$name changes the filter at once and saves it after the writes '
        'asked before', () async {
      final settings = FakeSettingsRepository();
      final container = _containerWith(settings, filter: _doneAndHigh);
      final ahead = Completer<void>();
      unawaited(container.read(writeQueueProvider).run(() => ahead.future));

      change(container.read(boardFilterProvider.notifier));

      expect(container.read(boardFilterProvider), expected);
      await pumpEventQueue();
      expect(settings.written, isEmpty);
      ahead.complete();
      await pumpEventQueue();
      expect(settings.written, [
        (SettingKey.boardFilter, saveFilter(expected)),
      ]);
    });
  }

  test('search looks for the words and saves nothing', () async {
    final settings = FakeSettingsRepository();
    final container = _containerWith(settings, filter: _done);

    container.read(boardFilterProvider.notifier).search('ceia');
    await pumpEventQueue();

    expect(container.read(boardFilterProvider), _done.withText('ceia'));
    expect(settings.written, isEmpty);
  });

  testWidgets('clearAll says so for 1,4 s, as a success', (tester) async {
    final container = _containerWith(
      FakeSettingsRepository(),
      filter: BoardFilter.empty.withText('ceia'),
    );

    container.read(boardFilterProvider.notifier).clearAll();

    expect(container.read(boardFilterProvider), BoardFilter.empty);
    final message = container.read(statusMessageProvider);
    expect(message?.text, 'filtros limpos');
    expect(message?.kind, StatusMessageKind.success);
    await tester.pump(const Duration(milliseconds: 1399));
    expect(container.read(statusMessageProvider), isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(container.read(statusMessageProvider), isNull);
  });

  test('clearAll does nothing when the filter keeps every task', () async {
    final settings = FakeSettingsRepository();
    final container = _containerWith(settings);

    container.read(boardFilterProvider.notifier).clearAll();
    await pumpEventQueue();

    expect(container.read(statusMessageProvider), isNull);
    expect(settings.written, isEmpty);
  });

  testWidgets('keeps the new filter and says so for 2,6 s when it cannot '
      'save', (tester) async {
    final container = _containerWith(
      FakeSettingsRepository(failure: Exception('disk full')),
    );

    container
        .read(boardFilterProvider.notifier)
        .toggle(FilterFacet.status, 'done');
    await tester.pump();

    expect(container.read(boardFilterProvider), _done);
    final message = container.read(statusMessageProvider);
    expect(message?.text, 'não consegui salvar os filtros');
    expect(message?.kind, StatusMessageKind.failure);
    await tester.pump(const Duration(milliseconds: 2599));
    expect(container.read(statusMessageProvider), isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(container.read(statusMessageProvider), isNull);
  });

  test('says nothing of a failed save when a newer one was made', () async {
    final container = _containerWith(
      FakeSettingsRepository(failure: Exception('disk full'), failingWrite: 1),
    );

    container.read(boardFilterProvider.notifier)
      ..toggle(FilterFacet.status, 'done')
      ..toggle(FilterFacet.priority, '3');
    await pumpEventQueue();

    expect(container.read(statusMessageProvider), isNull);
  });

  test('a choice is heard as a touch, clearing all as something that closes, '
      'and the words that are written are not', () {
    final sounds = RecordedSounds();
    final filter = _containerWith(
      FakeSettingsRepository(),
      playSound: sounds.play,
    ).read(boardFilterProvider.notifier);

    filter.toggle(FilterFacet.status, 'done');
    expect(sounds.asked, [AppSound.tick]);
    filter.clear(FilterFacet.status);
    expect(sounds.asked, [AppSound.tick, AppSound.tick]);
    sounds.clear();

    filter.clearAll();
    filter.search('ceia');
    expect(sounds.asked, isEmpty);
    filter.clearAll();
    expect(sounds.asked, [AppSound.close]);
  });
}
