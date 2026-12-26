import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

import '../support/clock/moved_clock.dart';
import '../support/drag/block_in_hand.dart';
import '../support/drag/size_in_hand.dart';
import '../support/drag/size_of_agenda.dart';
import '../support/fakes/watched_tasks_repository.dart';
import '../support/motion/last_minute.dart';
import '../support/platform/on_windows.dart';
import '../support/tasks/agenda_tasks.dart';

const String _turned = 'virou o dia: 1 tarefa foi para atrasado';

/// Shows the agenda at the last minute of [day], with `noon` from 12:00 to
/// 14:00 of it.
Future<(ProviderContainer, MovedClock)> _pumpEndOf(
  WidgetTester tester,
  Day day,
) {
  return pumpLastMinute(
    tester,
    view: AppView.agenda,
    start: DateTime(day.year, day.month, day.dayOfMonth, 23, 59),
    tasks: [timedTask('noon', start: 12, end: 14, day: day)],
    overrides: [watchedTasksRepository()],
  );
}

/// Takes the clock to the midnight after [day], and lets the app read it.
Future<void> _passMidnight(WidgetTester tester, MovedClock clock, Day day) {
  final next = day.addDays(1);
  return clock.pass(tester, DateTime(next.year, next.month, next.dayOfMonth));
}

void main() {
  for (final (name, day) in [
    ('a thursday', Day(2026, 12, 24)),
    // The week that is open changes with the day.
    ('a sunday', Day(2026, 12, 27)),
  ]) {
    final next = day.addDays(1);

    testWidgets('a block in the hand at the midnight of $name is saved where '
        'it is dropped, and only then the day turns, all of it', (
      tester,
    ) async {
      final (container, clock) = await _pumpEndOf(tester, day);
      final hand = await BlockInHand.take(tester, 'noon');
      await hand.bringBy(const Offset(0, 4 * quarterHeight));

      await _passMidnight(tester, clock, day);
      await tester.pump();
      expect(agendaTargetOf(tester), '${day.code} 13:00-15:00');
      expect(container.read(todayProvider), day);
      expect(container.openCode, day.code);

      await hand.drop();
      await settleTurn(tester);

      final tasks =
          container.read(tasksRepositoryProvider) as WatchedTasksRepository;
      final saved = tasks.saved.first;
      expect('${saved.day.code} ${saved.startTime}', '${day.code} 13:00');
      final task = await tester.runAsync(() => tasks.find('noon'));
      expect((task?.day, task?.lateFromDay), (next, day));
      expect(container.read(todayProvider), next);
      expect(container.openCode, next.code);
      expect(container.toasts, [_turned]);
      expect(agendaDragOf(tester), isNull);
      await letNoticesLeave(tester);
    }, variant: onWindows);

    testWidgets('the hours in the hand at the midnight of $name keep the size '
        'that they are left in, and only then the day turns', (tester) async {
      final (container, clock) = await _pumpEndOf(tester, day);
      final hand = await SizeInHand.press(tester, onTheHours(tester));
      await hand.bringBy(const Offset(0, 30));

      await _passMidnight(tester, clock, day);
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
      expect(container.toasts, [_turned]);
      await letNoticesLeave(tester);
    }, variant: onWindows);
  }
}
