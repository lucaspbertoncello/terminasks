import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/startup_file.dart';
import '../../support/oracle/measured_moment.dart';

void main() {
  late StartupFile file;

  setUp(() => file = StartupFile());

  test('a new file opens on the day of the clock, with no filter', () async {
    final ready = await file.loadReady();

    expect(ready.today, Day(2026, 12, 24));
    expect(ready.look.filter, BoardFilter.empty);
  });

  test('a new file gets its first rows at the time of the clock', () async {
    final ready = await file.loadReady();

    final rows = await rowsOf(ready.database, 'categories');
    expect(rows, isNotEmpty);
    expect(
      rows.map((row) => row['created_at']),
      everyElement(measuredMoment.toUtc().toIso8601String()),
    );
  });

  test('the saved filter comes back', () async {
    final filter = BoardFilter.empty
        .toggled(FilterFacet.priority, '4')
        .toggled(FilterFacet.status, 'late');
    await file.saveSetting(SettingKey.boardFilter, saveFilter(filter));

    expect((await file.loadReady()).look.filter, filter);
  });

  test('a filter that cannot be read opens empty and stays saved', () async {
    await file.saveSetting(SettingKey.boardFilter, '{');

    final ready = await file.loadReady();

    expect(ready.look.filter, BoardFilter.empty);
    final settings = SettingsRepository(
      ready.database,
      now: () => measuredMoment,
    );
    expect(await settings.read(SettingKey.boardFilter), '{');
  });
}
