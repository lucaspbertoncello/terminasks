import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';
import 'package:terminasks/ui/heatmap/initial_heat_choice_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/sound/recorded_sounds.dart';

final BoardFilter _home = BoardFilter.empty.toggled(
  FilterFacet.category,
  'home',
);
final BoardFilter _homeAndNone = _home.toggled(FilterFacet.category, 'none');

final HeatChoice _start = HeatChoice(
  measure: HeatMeasure.hours,
  unit: HeatUnit.week,
  filter: _home,
);

typedef _Change = void Function(HeatChoiceNotifier choice);

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  ProviderContainer containerWith(
    FakeSettingsRepository settings, {
    HeatChoice? choice,
  }) {
    return ProviderContainer.test(
      overrides: [
        initialHeatChoiceProvider.overrideWithValue(choice ?? _start),
        settingsRepositoryProvider.overrideWithValue(settings),
        soundPlayerProvider.overrideWithValue(sounds.play),
      ],
    );
  }

  test('starts with the choice of the startup', () {
    final container = containerWith(FakeSettingsRepository());

    expect(container.read(heatChoiceProvider), _start);
  });

  for (final (name, change, expected, key, value)
      in <(String, _Change, HeatChoice, SettingKey, String)>[
        (
          'another measure',
          (choice) => choice.chooseMeasure(HeatMeasure.rate),
          _start.copyWith(measure: HeatMeasure.rate),
          SettingKey.heatMeasure,
          'rate',
        ),
        (
          'another unit',
          (choice) => choice.chooseUnit(HeatUnit.year),
          _start.copyWith(unit: HeatUnit.year),
          SettingKey.heatUnit,
          'year',
        ),
        (
          'one category more',
          (choice) => choice.toggleCategory('none'),
          _start.copyWith(filter: _homeAndNone),
          SettingKey.heatCategories,
          saveFilter(_homeAndNone),
        ),
        (
          'one category less',
          (choice) => choice.toggleCategory('home'),
          _start.copyWith(filter: BoardFilter.empty),
          SettingKey.heatCategories,
          saveFilter(BoardFilter.empty),
        ),
        (
          'every category',
          (choice) => choice.clearCategories(),
          _start.copyWith(filter: BoardFilter.empty),
          SettingKey.heatCategories,
          saveFilter(BoardFilter.empty),
        ),
      ]) {
    test('$name changes at once, without a sound, and saves only '
        'itself', () async {
      final settings = FakeSettingsRepository();
      final container = containerWith(settings);

      change(container.read(heatChoiceProvider.notifier));

      expect(container.read(heatChoiceProvider), expected);
      await pumpEventQueue();
      expect(settings.written, [(key, value)]);
      expect(sounds.asked, isEmpty);
      expect(container.read(statusMessageProvider), isNull);
    });
  }

  test('what is already chosen is not saved', () async {
    final settings = FakeSettingsRepository();
    final container = containerWith(settings, choice: const HeatChoice());

    container.read(heatChoiceProvider.notifier)
      ..chooseMeasure(HeatMeasure.done)
      ..chooseUnit(HeatUnit.month)
      ..clearCategories();
    await pumpEventQueue();

    expect(container.read(heatChoiceProvider), const HeatChoice());
    expect(settings.written, isEmpty);
  });

  for (final (name, change, isKept, text)
      in <(String, _Change, bool Function(HeatChoice choice), String)>[
        (
          'measure',
          (choice) => choice.chooseMeasure(HeatMeasure.rate),
          (choice) => choice.measure == HeatMeasure.rate,
          'não consegui salvar a medida',
        ),
        (
          'unit',
          (choice) => choice.chooseUnit(HeatUnit.day),
          (choice) => choice.unit == HeatUnit.day,
          'não consegui salvar a seleção',
        ),
        (
          'category',
          (choice) => choice.toggleCategory('none'),
          (choice) => choice.filter == _homeAndNone,
          'não consegui salvar as categorias',
        ),
      ]) {
    test('a $name that cannot be saved stays, and the status bar says '
        'so', () async {
      final container = containerWith(
        FakeSettingsRepository(failure: Exception('disk full')),
      );

      change(container.read(heatChoiceProvider.notifier));
      await pumpEventQueue();

      expect(isKept(container.read(heatChoiceProvider)), isTrue);
      final message = container.read(statusMessageProvider);
      expect(message?.text, text);
      expect(message?.kind, StatusMessageKind.failure);
    });
  }
}
