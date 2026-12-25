import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';

// Wide enough for a block of any day to have its box, and low.
const Size _window = Size(1920, 640);

Future<void> _go(WidgetTester tester, AppLifecycleState state) async {
  tester.binding.handleAppLifecycleStateChanged(state);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, tabs) in [('a block', 0), ('its box', 1)]) {
    testWidgets('with the focus on $name, the agenda stays where it was '
        'scrolled to when the person comes back from another window', (
      tester,
    ) async {
      // In a test, the focus only follows the window after it is asked to.
      FocusManager.instance.listenToApplicationLifecycleChangesIfSupported();
      final container = await pumpAgendaDay(
        tester,
        tasks: [
          timedTask('morning', start: 7, end: 8),
          timedTask('night', start: 21, end: 23),
        ],
        physicalSize: _window,
      );
      await pressCharacter(tester, 'j');
      await tester.pump(const Duration(seconds: 1));
      for (var press = 0; press < tabs; press++) {
        await pressTab(tester);
      }
      final by = Offset(0, 300 - agendaScroll(tester).pixels);
      await turnWheel(tester, agendaSight(tester).center, by);
      expect(agendaScroll(tester).pixels, 300);

      await _go(tester, AppLifecycleState.inactive);
      expect(hasFocus(tester, agendaBlock('morning')), isFalse);
      await _go(tester, AppLifecycleState.resumed);

      expect(hasFocus(tester, agendaBlock('morning')), isTrue);
      expect(agendaScroll(tester).pixels, 300);

      for (var press = tabs; press < 2; press++) {
        await pressTab(tester);
      }
      expect(container.read(selectedTaskProvider), 'night');
      expectWholeInSight(tester, agendaBlock('night'));
    }, variant: onWindows);
  }
}
