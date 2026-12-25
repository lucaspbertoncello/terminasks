import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../support/input/press_tone_key.dart';
import '../../support/pump/pump_saved_app.dart';
import '../../support/pump/pump_themed.dart';

void main() {
  late Directory folder;
  late File file;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('terminasks-tone-');
    file = File('${folder.path}/terminasks/terminasks.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  testWidgets('the chosen tone is there when the app opens again', (
    tester,
  ) async {
    useScreen(tester);

    // The database answers from another isolate, in real time.
    await tester.runAsync(() async {
      final first = await openSavedApp(tester, file);
      expect(_toneOnScreen(tester), Tone.dark);
      await pressToneKey(tester);
      await waitForSaved(file, SettingKey.mode, 'light');
      await closeSavedApp(tester, first);

      final second = await openSavedApp(tester, file);
      expect(_toneOnScreen(tester), Tone.light);
      await closeSavedApp(tester, second);
    });
  });
}

Tone _toneOnScreen(WidgetTester tester) {
  return TerminalTheme.of(tester.element(find.byType(AppShell))).tone;
}
