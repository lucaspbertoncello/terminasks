import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/saved_look.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/settings/settings_repository.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';

import '../../support/database/screen_connection.dart';
import '../../support/oracle/measured_moment.dart';

/// The settings of a new database in memory.
SettingsRepository _settings() {
  final database = AppDatabase(screenConnection(), now: () => measuredMoment);
  addTearDown(database.close);
  return SettingsRepository(database, now: () => measuredMoment);
}

void main() {
  test('with nothing saved, the app looks as it starts', () async {
    final look = await readSavedLook(_settings());

    expect((look.tone, look.unknownTone), (Tone.dark, null));
    expect((look.font, look.unknownFont), (AppFont.geist, null));
    expect(look.filter, BoardFilter.empty);
    expect(look.view, AppView.board);
    expect(look.agendaSize.hourHeight, AgendaSize.standard.hourHeight);
    expect(look.heatChoice, const HeatChoice());
    expect(look.isSoundOn, isTrue);
  });

  test('what was saved comes back, and what nobody knows is told', () async {
    final settings = _settings();
    await settings.write(SettingKey.mode, 'light');
    await settings.write(SettingKey.font, 'azul');
    await settings.write(SettingKey.view, 'agenda');
    await settings.write(SettingKey.sound, 'off');

    final look = await readSavedLook(settings);

    expect(look.tone, Tone.light);
    expect((look.font, look.unknownFont), (AppFont.geist, 'azul'));
    expect(look.view, AppView.agenda);
    expect(look.isSoundOn, isFalse);
  });
}
