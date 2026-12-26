import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/fakes/watched_tasks_repository.dart';
import '../../../support/tasks/agenda_tasks.dart';

final Day _today = Day(2026, 12, 24);
final Day _tuesday = Day(2026, 12, 22);
final Day _lastThursday = Day(2026, 12, 17);

final Task _block = timedTask('block', start: 9, end: 10, day: _tuesday);
final Task _chip = anyTimeTask('chip', day: Day(2026, 12, 25));
final Task _late = lateTask('late', from: _lastThursday);

void main() {
  late ProviderContainer container;
  late ProviderSubscription<Task?> selected;

  setUp(() async {
    container = await boardContainer(
      tasks: [_block, _chip, _late],
      overrides: [watchedTasksRepository()],
    );
    container.read(viewActionsProvider).show(AppView.agenda);
    selected = container.listen(selectedCardProvider, (_, _) {});
    await boardLoaded(container);
  });

  void select(String id) {
    container.read(selectedTaskProvider.notifier).select(id);
  }

  Future<void> open(Day day) {
    container.read(openDayProvider.notifier).open(day);
    return pumpEventQueue();
  }

  test(
    'with the agenda on screen, it is a task of any day of the week',
    () async {
      await pumpEventQueue();
      expect(selected.read(), isNull);

      for (final task in [_block, _chip, _late]) {
        select(task.id);
        await pumpEventQueue();
        expect(selected.read(), task);
      }
    },
  );

  test('it is null in another week, and comes back with its own', () async {
    select('block');

    await open(Day(2026, 12, 30));
    expect(selected.read(), isNull);

    await open(_today);
    expect(selected.read(), _block);
  });

  test('a late one is also in the week that it comes from', () async {
    await open(_lastThursday);

    select('late');
    await pumpEventQueue();

    expect(selected.read(), _late);
  });

  test('the filter of the board leaves none out', () async {
    container
        .read(boardFilterProvider.notifier)
        .toggle(FilterFacet.status, TaskStatus.done.code);
    select('late');
    await pumpEventQueue();

    expect(selected.read(), _late);

    container.read(viewActionsProvider).show(AppView.board);
    await pumpEventQueue();
    expect(selected.read(), isNull);
  });

  test('once nobody asks for it, the weeks of the agenda are let go', () async {
    final repository =
        container.read(tasksRepositoryProvider) as WatchedTasksRepository;
    select('late');
    await open(_lastThursday);
    expect(repository.letGo, isEmpty);

    selected.close();
    await pumpEventQueue();

    // The one of today: the board goes on with the one that is open.
    expect(repository.letGo, [_today.weekStart]);
  });
}
