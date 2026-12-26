import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

void main() {
  test('the mode is saved under "mode"', () {
    expect(SettingKey.mode.code, 'mode');
  });

  test('the font is saved under "font"', () {
    expect(SettingKey.font.code, 'font');
  });

  test('the filter of the board is saved under "board_filter"', () {
    expect(SettingKey.boardFilter.code, 'board_filter');
  });

  test('the sound is saved under "sound"', () {
    expect(SettingKey.sound.code, 'sound');
  });

  test('the view and the size of the agenda are saved under names of their '
      'own', () {
    expect(SettingKey.view.code, 'view');
    expect(SettingKey.agendaRowHeight.code, 'agenda_row_height');
    expect(SettingKey.agendaDayWidth.code, 'agenda_day_width');
  });

  test('the choice of the heatmap is saved under names of its own', () {
    expect(SettingKey.heatMeasure.code, 'heat_measure');
    expect(SettingKey.heatUnit.code, 'heat_unit');
    expect(SettingKey.heatCategories.code, 'heat_categories');
  });
}
