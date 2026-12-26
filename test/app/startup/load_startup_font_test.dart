import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

import '../../support/database/startup_file.dart';

void main() {
  late StartupFile file;

  setUp(() => file = StartupFile());

  for (final (saved, font, unknown) in [
    (null, AppFont.geist, null),
    ('plex', AppFont.plex, null),
    ('azul', AppFont.geist, 'azul'),
  ]) {
    test('with "$saved" saved, it opens in ${font.name} and the unknown font '
        'is $unknown', () async {
      if (saved != null) {
        await file.saveSetting(SettingKey.font, saved);
      }

      final ready = await file.loadReady();

      expect(ready.look.font, font);
      expect(ready.look.unknownFont, unknown);
      expect(ready.look.unknownTone, isNull);
    });
  }
}
