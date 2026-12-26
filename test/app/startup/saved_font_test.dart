import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/font/font_provider.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

import '../../support/pump/pump_saved_app.dart';
import '../../support/pump/pump_themed.dart';

void main() {
  late Directory folder;
  late File file;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('terminasks-font-');
    file = File('${folder.path}/terminasks/terminasks.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  testWidgets('the chosen font is there when the app opens again', (
    tester,
  ) async {
    useScreen(tester);

    // The database answers from another isolate, in real time.
    await tester.runAsync(() async {
      final first = await openSavedApp(tester, file);
      expect(_fontOnScreen(tester), AppFont.geist);
      await tester.container().read(fontProvider.notifier).use(AppFont.source);
      await waitForSaved(file, SettingKey.font, 'source');
      await closeSavedApp(tester, first);

      final second = await openSavedApp(tester, file);
      expect(_fontOnScreen(tester), AppFont.source);
      await closeSavedApp(tester, second);
    });
  });
}

AppFont _fontOnScreen(WidgetTester tester) {
  return TerminalTheme.of(tester.element(find.byType(AppShell))).font;
}
