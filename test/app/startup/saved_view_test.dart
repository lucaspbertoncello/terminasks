import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/columns/board_columns_view.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/input/press_character.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/pump/pump_heatmap.dart';
import '../../support/pump/pump_saved_app.dart';
import '../../support/pump/pump_themed.dart';

void main() {
  late Directory folder;
  late File file;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('terminasks-view-');
    file = File('${folder.path}/terminasks/terminasks.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  for (final (view, key, pane) in [
    (AppView.agenda, 'v', agendaPane),
    (AppView.heatmap, 'V', heatmapBox),
  ]) {
    testWidgets(
      'the ${view.name} that was on screen is there when the app opens '
      'again',
      (tester) async {
        useScreen(tester);

        // The database answers from another isolate, in real time.
        await tester.runAsync(() async {
          final first = await openSavedApp(tester, file);
          expect(find.byType(BoardColumnsView), findsOneWidget);
          await pressCharacter(tester, key);
          await waitForSaved(file, SettingKey.view, view.code);
          await closeSavedApp(tester, first);

          final second = await openSavedApp(tester, file);
          expect(tester.container().read(viewProvider), view);
          expect(pane, findsOneWidget);
          expect(find.byType(BoardColumnsView), findsNothing);
          await closeSavedApp(tester, second);
        });
      },
    );
  }
}
