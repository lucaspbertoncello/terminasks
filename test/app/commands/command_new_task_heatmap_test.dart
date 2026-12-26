import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/selection/arriving_card_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/heatmap/heatmap_keys.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/is_with_frame.dart';
import '../../support/motion/trip_scene.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_heatmap.dart';
import '../../support/pump/pump_heatmap_detail.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  for (final (name, goBack) in [
    presses(LogicalKeyboardKey.enter),
    writes('v'),
  ]) {
    testWidgets('"nova" over the map tells the new task, which counts there, '
        'and $name goes back to a board with no card selected', (tester) async {
      final container = await pumpDay(
        tester,
        tasks: [sampleTask()],
        heatChoice: const HeatChoice(unit: HeatUnit.day),
        overrides: [
          opensOnHeatmap,
          newIdProvider.overrideWithValue(() => 'new'),
        ],
      );
      expect(detailPart('task:1'), findsNothing);

      await runCommand(tester, 'nova Jantar @21');

      expect(find.text('criada: Jantar'), findsOne);
      expect(container.read(viewProvider), AppView.heatmap);
      expect(detailPart('task:1'), findsOne);
      expect(container.selected, isNull);
      expect(container.read(arrivingCardProvider), isNull);

      await goBack(tester);
      await settleLayer(tester);

      expect(container.read(viewProvider), AppView.board);
      expect(cardPart('new'), findsOne);
      expect(container.selected, isNull);
      expect(hasFocus(tester, cardPart('new')), isFalse);
      expect(isWithFrame(), isTrue);
    }, variant: onWindows);
  }

  testWidgets('after "nova" the keys still walk over the map', (tester) async {
    await pumpDay(tester, overrides: [opensOnHeatmap]);

    await runCommand(tester, 'nova Jantar');
    await pressInApp(tester, writes('j'));

    expect(openDayOf(tester), Day(2026, 12, 25));
    expect(isOnMap(tester), isTrue);
  }, variant: onWindows);
}
