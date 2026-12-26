import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

import '../../support/database/startup_file.dart';
import '../../support/oracle/measured_moment.dart';

void main() {
  late StartupFile file;

  setUp(() => file = StartupFile());

  test('a new file has the standard choice of the heatmap', () async {
    expect((await file.loadReady()).look.heatChoice, const HeatChoice());
  });

  test('the saved choice of the heatmap comes back', () async {
    await file.saveSetting(SettingKey.heatMeasure, 'hours');
    await file.saveSetting(SettingKey.heatUnit, 'week');
    await file.saveSetting(SettingKey.heatCategories, '{"category":["home"]}');

    final ready = await file.loadReady();

    expect(
      ready.look.heatChoice,
      HeatChoice(
        measure: HeatMeasure.hours,
        unit: HeatUnit.week,
        filter: BoardFilter.empty.toggled(FilterFacet.category, 'home'),
      ),
    );
    expect(ready.look.filter, BoardFilter.empty);
  });

  test('what cannot be read is the standard one and stays saved', () async {
    const unknown = {
      SettingKey.heatMeasure: 'weight',
      SettingKey.heatUnit: 'decade',
      SettingKey.heatCategories: '{not json',
    };
    for (final MapEntry(:key, :value) in unknown.entries) {
      await file.saveSetting(key, value);
    }

    final ready = await file.loadReady();

    expect(ready.look.heatChoice, const HeatChoice());
    final settings = SettingsRepository(
      ready.database,
      now: () => measuredMoment,
    );
    for (final MapEntry(:key, :value) in unknown.entries) {
      expect(await settings.read(key), value);
    }
  });
}
