import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../support/heatmap/heatmap_keys.dart';
import '../support/input/focused_name.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';

void main() {
  for (final (from, character, there, month) in [
    (Day(2026, 12, 28), '}', Day(2027, 1, 4), 'dezembro de 2027'),
    (Day(2027, 5, 13), 't', Day(2026, 12, 24), 'dezembro de 2026'),
  ]) {
    testWidgets('the focus on a month stays on it when `$character` takes the '
        'map to another year', (tester) async {
      await pumpMapOn(tester, from);
      await tabToButton(tester, 'dezembro de ${from.year}');

      await pressInApp(tester, writes(character));
      await waitForDatabase(tester);

      expect(openDayOf(tester), there);
      expect(focusedName(), month);
    }, variant: onWindows);
  }
}
