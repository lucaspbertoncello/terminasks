import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

// The gap, and what stays between a list and the side of the window.
const double _taken = 12;

void main() {
  // Around the window in which each one has just the room that it needs.
  for (final (field, open, roomNeeded, lowest) in [
    ('dayField', 'calendar', 268.0, 640.0),
    ('startField', 'picker', 204.0, 560.0),
    ('categoryField', 'picker', 300.0, 1000.0),
  ]) {
    testWidgets('what hangs from $field opens above it only when there are '
        'less than $roomNeeded px below, and more above', (tester) async {
      final sides = <bool>{};
      for (var step = 0; step < 24; step++) {
        final window = Size(1200, lowest + step * 10);
        await tester.pumpWidget(const SizedBox());
        await pumpTaskForm(tester, form: essayForm(), physicalSize: window);
        await clickOnForm(tester, field);

        final owner = tester.getRect(formPart(field));
        final below = window.height - owner.bottom - _taken;
        final isAbove = below < roomNeeded && owner.top - _taken > below;
        final list = tester.getRect(formPart(open));
        expect(
          isAbove ? list.bottom : list.top,
          isAbove ? owner.top - 4 : owner.bottom + 4,
          reason: '$window',
        );
        sides.add(isAbove);
      }
      expect(sides, {true, false});
    }, variant: onWindows);
  }
}
