import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

import '../support/drag/size_in_hand.dart';
import '../support/drag/size_of_agenda.dart';
import '../support/motion/held_turn.dart';
import '../support/motion/last_minute.dart';
import '../support/platform/on_windows.dart';

void main() {
  for (final (name, day) in [
    ('a thursday', Day(2026, 12, 24)),
    // The week that is open changes with the day.
    ('a sunday', Day(2026, 12, 27)),
  ]) {
    final next = day.addDays(1);

    testWidgets('the hours in the hand at the midnight of $name keep the size '
        'that they are left in, and only then the day turns', (tester) async {
      final (container, clock) = await pumpEndOf(tester, day);
      final hand = await SizeInHand.press(tester, onTheHours(tester));
      await hand.bringBy(const Offset(0, 30));

      await passMidnight(tester, clock, day);
      await tester.pump();
      expect(isSizing(tester), isTrue);
      expect(container.read(todayProvider), day);
      expect(container.openCode, day.code);

      await hand.bringBy(const Offset(0, 60));
      await hand.drop();
      await settleTurn(tester);

      expect(savedSettings(tester), [(SettingKey.agendaRowHeight, '64')]);
      expect(agendaSizeOf(tester).hourHeight, 64);
      expect(container.read(todayProvider), next);
      expect(container.openCode, next.code);
      expect(container.toasts, [oneTurnedText]);
      await letNoticesLeave(tester);
    }, variant: onWindows);
  }

  for (final (:name, :placeOf, :way, cursor: _, key: _) in agendaGrips) {
    testWidgets('while the turn is being saved $name cannot be sized, and '
        'once it is over they can', (tester) async {
      final (container, clock) = await pumpEndOf(tester, Day(2026, 12, 24));
      final gate = holdWrites(container);
      await passMidnight(tester, clock, Day(2026, 12, 24));
      final size = agendaSizeOf(tester);

      final idle = await SizeInHand.press(tester, placeOf(tester));
      await idle.bringBy(way);
      expect(isSizing(tester), isFalse);
      expect(agendaSizeOf(tester), size);
      await idle.loseMouse();

      gate.complete();
      await settleTurn(tester);
      final hand = await SizeInHand.press(tester, placeOf(tester));
      await hand.bringBy(way);
      expect(isSizing(tester), isTrue);
      expect(agendaSizeOf(tester), isNot(size));
      await hand.drop();
      await letNoticesLeave(tester);
    }, variant: onWindows);
  }
}
