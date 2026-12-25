import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

void main() {
  test('the mode is saved under "mode"', () {
    expect(SettingKey.mode.code, 'mode');
  });
}
