import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/database/refused_writes.dart';
import '../../support/drag/block_in_hand.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/test_moments.dart';
import '../../support/tasks/agenda_tasks.dart';

const AppSound _pickUp = AppSound.pickUp;
const AppSound _tick = AppSound.tick;
const AppSound _drop = AppSound.drop;

const int _steps = 4;
const Offset _anHour = Offset(0, 4 * quarterHeight);

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  Future<void> pump(WidgetTester tester) {
    return pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
      playSound: sounds.play,
    );
  }

  // Today's app was measured with a mouse that stops as many times as this one,
  // and how many of them are jumps is not the same: see `agendaDragHour` and
  // `agendaStretch` of the measures.
  for (final (name, part) in [('moved', 'title'), ('stretched', 'grip')]) {
    testWidgets('a block that is $name by an hour ticks at each jump after the '
        'movement that took it', (tester) async {
      await pump(tester);
      final place = tester.getCenter(agendaBlock('noon', part));
      final hand = await BlockInHand.press(tester, place);

      final heard = [_pickUp];
      String? target;
      for (var step = 1; step <= _steps; step++) {
        await hand.bringBy(_anHour * (step / _steps));
        final next = agendaTargetOf(tester);
        expect(next, isNotNull);
        if (step > 1 && next != target) {
          heard.add(_tick);
        }
        target = next;
        expect(sounds.asked, heard, reason: 'step $step');
      }
      expect(heard.where((sound) => sound == _tick), hasLength(_steps - 1));

      await hand.drop();
      await waitUntilStill(tester);
      expect(sounds.asked, [...heard, _drop]);
    }, variant: onWindows);
  }

  for (final (accepts, heard) in [
    (true, [_pickUp, _tick, _drop]),
    (false, [_pickUp, _tick, _drop, AppSound.error]),
  ]) {
    testWidgets('a block taken to the next day is heard at the jump and at the '
        'drop, whatever the database says: '
        '${accepts ? 'accepted' : 'refused'}', (tester) async {
      await pump(tester);
      if (!accepts) {
        final database = tester.container().read(appDatabaseProvider);
        await tester.runAsync(() => refuseChanges(database, 'noon'));
      }

      final hand = await BlockInHand.take(tester, 'noon');
      expect(sounds.asked, [_pickUp]);
      await hand.bringToDay(Day(2026, 12, 25));
      await hand.drop();
      await waitUntilStill(tester);

      expect(sounds.asked, heard);
      await tester.pump(const Duration(seconds: 7));
    }, variant: onWindows);
  }
}
