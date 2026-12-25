import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../../support/database/board_container.dart';
import '../../support/fakes/watched_tasks_repository.dart';
import '../../support/tasks/sample_task.dart';

final Day _thisMonday = Day(2026, 12, 21);
final Day _lastMonday = Day(2026, 12, 14);
final Day _nextMonday = Day(2026, 12, 28);

/// A task of [_origin], open until today.
final Day _origin = Day(2026, 12, 17);

void main() {
  late ProviderContainer container;
  late ProviderSubscription<AsyncValue<AgendaWeek>> agenda;

  WatchedTasksRepository repository() =>
      container.read(tasksRepositoryProvider) as WatchedTasksRepository;

  Future<void> open(Day day) {
    container.read(openDayProvider.notifier).open(day);
    return pumpEventQueue();
  }

  setUp(() async {
    container = await boardContainer(
      tasks: [
        sampleTask(id: 'late').copyWith(lateFromDay: () => _origin),
        sampleTask(id: 'today'),
      ],
      overrides: [watchedTasksRepository()],
    );
    agenda = container.listen(agendaProvider, (_, _) {});
    await pumpEventQueue();
  });

  test(
    'another day of the same week reads nothing and changes nothing',
    () async {
      final week = agenda.read().requireValue;

      await open(Day(2026, 12, 21));
      await open(Day(2026, 12, 27));

      expect(repository().asked, [_thisMonday]);
      expect(agenda.read().requireValue, same(week));
    },
  );

  test('the weeks to come read only themselves', () async {
    await open(_nextMonday);

    expect(agenda.read().requireValue.days.first.day, _nextMonday);
    expect(repository().asked, [_thisMonday, _nextMonday]);
    expect(repository().letGo, [_thisMonday]);
  });

  test('a week that is over hears the one of today too: a late task done '
      'there leaves its first day', () async {
    await open(_origin);
    final plate = agenda.read().requireValue.days[3].blocks.single;
    expect(plate.task.id, 'late');
    expect(plate.outcome, AgendaOutcome.late);
    expect(repository().letGo, isEmpty);

    await container.read(taskActionsProvider).toggle('late');
    await pumpEventQueue();

    expect(agenda.read().requireValue.has('late'), isFalse);
  });

  test('once nobody watches it, the week of today is let go', () async {
    await open(_lastMonday);

    agenda.close();
    await pumpEventQueue();

    expect(repository().letGo, [_thisMonday]);
  });
}
