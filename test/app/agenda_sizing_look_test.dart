import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/agenda/item/agenda_block_face.dart';
import 'package:terminasks/ui/shared/day_name/day_name.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/drag/size_in_hand.dart';
import '../support/drag/size_of_agenda.dart';
import '../support/look/look_differences.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_agenda_state.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _friday = Day(2026, 12, 25);

bool _isBlockLit(WidgetTester tester, Finder block) {
  final face = find.descendant(
    of: block,
    matching: find.byType(AgendaBlockFace),
  );
  return tester.widget<AgendaBlockFace>(face).isHovered;
}

bool _isDayLit(WidgetTester tester, Finder day) {
  final name = find.descendant(of: day, matching: find.byType(DayName));
  return tester.widget<DayName>(name).isLit;
}

void main() {
  for (final (name, part, isLit) in [
    ('a block', agendaBlock('party'), _isBlockLit),
    ('a day of the header', agendaDay(_friday), _isDayLit),
  ]) {
    testWidgets(
      '$name under the mouse that drags the hours only lights up once '
      'they are let go',
      (tester) async {
        await pumpAgendaDay(
          tester,
          tasks: [timedTask('party', start: 16, end: 18, day: _friday)],
        );

        final hand = await SizeInHand.press(tester, onTheHours(tester));
        await hand.bringBy(const Offset(0, 6));
        await hand.bringMouseTo(tester.getCenter(part));
        await tester.pump();
        expect(isSizing(tester), isTrue);
        expect(isLit(tester, part), isFalse);

        // The hours changed on the way.
        await hand.bringMouseTo(tester.getCenter(part));
        await hand.drop();
        await tester.pump();
        expect(isLit(tester, part), isTrue);
      },
      variant: onWindows,
    );
  }

  for (final tone in Tone.values) {
    testWidgets('with the border after thursday 60 px on, the agenda is the '
        'one of today, in ${tone.code}', (tester) async {
      final state = await pumpAgendaState(tester, 'agendaSizingDays', tone);
      final hand = await SizeInHand.press(
        tester,
        borderBefore(tester, _friday),
      );

      await hand.bringBy(const Offset(60, 0));
      // What was under the mouse before the border got there dims again.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final differences = await lookDifferences(
        tester,
        state.look,
        tone: tone,
        covers: (_) => true,
      );
      expect(differences, isEmpty);
      final photo = await capturePixels(tester);
      final accent = clayPalette(tone).accent;
      for (final (x, isLine) in [
        (1256, false),
        (1257, true),
        (1258, true),
        (1259, false),
      ]) {
        final header = photo.column(x).sublist(274, 314);
        expect(
          header,
          everyElement(isLine ? accent : isNot(accent)),
          reason: '$x',
        );
      }
      await hand.drop();
    }, variant: onWindows);
  }
}
