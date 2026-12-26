import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';

import '../../support/drag/size_in_hand.dart';
import '../../support/input/press_character.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_saved_app.dart';
import '../../support/pump/pump_themed.dart';

void main() {
  late Directory folder;
  late File file;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('terminasks-agenda-size-');
    file = File('${folder.path}/terminasks/terminasks.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  testWidgets('the size of the hours and of the days is there when the app '
      'opens again', (tester) async {
    useScreen(tester);
    AgendaSize size() => tester.container().read(agendaSizeProvider);

    // The database answers from another isolate, in real time.
    await tester.runAsync(() async {
      final first = await openSavedApp(tester, file);
      await pressCharacter(tester, 'v');
      await tester.pump();
      await pressCharacter(tester, '+');
      await tester.pump();
      final days = find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> && key.value.startsWith('header:');
      });
      final border = tester.getRect(days.at(3)).centerLeft;
      final hand = await SizeInHand.press(tester, border);
      await hand.bringBy(const Offset(40, 0));
      await hand.drop();
      final left = size();
      expect(left.hourHeight, 50);
      expect(left.dayWidths, isNotNull);
      await waitForSaved(file, SettingKey.agendaRowHeight, '50');
      await waitForSaved(file, SettingKey.agendaDayWidth, left.savedDayWidths);
      await closeSavedApp(tester, first);

      final second = await openSavedApp(tester, file);
      expect(size(), left);
      await closeSavedApp(tester, second);
    });
  }, variant: onWindows);
}
