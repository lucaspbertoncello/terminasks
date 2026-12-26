import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';

import '../../support/pump/pump_saved_app.dart';
import '../../support/pump/pump_themed.dart';

void main() {
  late Directory folder;
  late File file;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('terminasks-heatmap-');
    file = File('${folder.path}/terminasks/terminasks.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  testWidgets('what was chosen in the heatmap is there when the app opens '
      'again', (tester) async {
    useScreen(tester);
    final none = BoardFilter.empty.toggled(FilterFacet.category, 'none');

    // The database answers from another isolate, in real time.
    await tester.runAsync(() async {
      final first = await openSavedApp(tester, file);
      expect(tester.container().read(heatChoiceProvider), const HeatChoice());
      tester.container().read(heatChoiceProvider.notifier)
        ..chooseMeasure(HeatMeasure.hours)
        ..chooseUnit(HeatUnit.day)
        ..toggleCategory('none');
      await waitForSaved(file, SettingKey.heatMeasure, 'hours');
      await waitForSaved(file, SettingKey.heatUnit, 'day');
      await waitForSaved(file, SettingKey.heatCategories, saveFilter(none));
      await closeSavedApp(tester, first);

      final second = await openSavedApp(tester, file);
      expect(
        tester.container().read(heatChoiceProvider),
        HeatChoice(
          measure: HeatMeasure.hours,
          unit: HeatUnit.day,
          filter: none,
        ),
      );
      await closeSavedApp(tester, second);
    });
  });
}
