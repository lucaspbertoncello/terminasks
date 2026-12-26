import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/motion/trip_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/sample_task.dart';

void main() {
  for (final (name, press) in <(String, Future<void> Function(WidgetTester))>[
    ('Enter on', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.enter)),
    ('F with the focus on', (tester) => pressCharacter(tester, 'F')),
  ]) {
    testWidgets('$name resetar gives the next key to the board, and not to the '
        'search', (tester) async {
      final container = await pumpDay(tester, tasks: [sampleTask()]);
      await pressCharacter(tester, '/');
      await tester.pump();
      await writeText(tester, 'abc');
      await pressTab(tester);
      expect(hasFocus(tester, filterPart('clearFilters')), isTrue);

      await press(tester);
      await settleLayer(tester);

      expect(container.read(boardFilterProvider), BoardFilter.empty);
      expect(isWithFrame(), isTrue);
      expect(await pressCharacter(tester, 'j'), isTrue);
      await tester.pump();
      expect(container.selected, 't1');
      final search = tester.widget<EditableText>(find.byType(EditableText));
      expect(search.controller.text, isEmpty);
    }, variant: onWindows);
  }
}
