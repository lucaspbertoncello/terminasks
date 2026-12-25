import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

void main() {
  test('the mode is saved under "mode"', () {
    expect(SettingKey.mode.code, 'mode');
  });

  test('the filter of the board is saved under "board_filter"', () {
    expect(SettingKey.boardFilter.code, 'board_filter');
  });
}
