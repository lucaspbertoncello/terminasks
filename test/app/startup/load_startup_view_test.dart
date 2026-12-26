import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/views/app_view.dart';

import '../../support/database/startup_file.dart';
import '../../support/oracle/measured_moment.dart';

const String _widths = '[1,2,1,1,0.5,0.5,1]';

void main() {
  late StartupFile file;

  setUp(() => file = StartupFile());

  test('a new file opens on the board, with the standard agenda', () async {
    final ready = await file.loadReady();

    expect(ready.look.view, AppView.board);
    expect(ready.look.agendaSize, AgendaSize.standard);
  });

  test('the saved view and the saved size of the agenda come back', () async {
    await file.saveSetting(SettingKey.view, 'agenda');
    await file.saveSetting(SettingKey.agendaRowHeight, '60');
    await file.saveSetting(SettingKey.agendaDayWidth, _widths);

    final ready = await file.loadReady();

    expect(ready.look.view, AppView.agenda);
    expect(ready.look.agendaSize.hourHeight, 60);
    expect(ready.look.agendaSize.dayWidths, [1, 2, 1, 1, 0.5, 0.5, 1]);
  });

  test('what cannot be read is the standard one and stays saved, and the rest '
      'comes back', () async {
    final unknown = {
      SettingKey.view: 'mes',
      SettingKey.agendaRowHeight: 'alta',
    };
    for (final MapEntry(:key, :value) in unknown.entries) {
      await file.saveSetting(key, value);
    }
    await file.saveSetting(SettingKey.agendaDayWidth, _widths);

    final ready = await file.loadReady();

    expect(ready.look.view, AppView.board);
    expect(ready.look.agendaSize.hourHeight, AgendaSize.standard.hourHeight);
    expect(ready.look.agendaSize.dayWidths, isNotNull);
    final settings = SettingsRepository(
      ready.database,
      now: () => measuredMoment,
    );
    for (final MapEntry(:key, :value) in unknown.entries) {
      expect(await settings.read(key), value);
    }
  });
}
