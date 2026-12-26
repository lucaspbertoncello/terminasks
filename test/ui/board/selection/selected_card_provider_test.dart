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
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Task _onFriday = sampleTask(id: 't2').copyWith(day: Day(2026, 12, 25));

void main() {
  late ProviderContainer container;

  setUp(() async {
    container = await boardContainer(tasks: [sampleTask(), _onFriday]);
    container.listen(selectedCardProvider, (_, _) {});
    await boardLoaded(container);
  });

  void select(String id) {
    container.read(selectedTaskProvider.notifier).select(id);
  }

  void open(Day day) => container.read(openDayProvider.notifier).open(day);

  test('gives the selected task, as it is now', () async {
    expect(container.read(selectedCardProvider), isNull);
    select('t1');
    expect(container.read(selectedCardProvider), sampleTask());

    final changed = sampleTask().copyWith(title: 'Podar a roseira');
    await container.read(tasksRepositoryProvider).save(changed);
    await pumpEventQueue();

    expect(container.read(selectedCardProvider), changed);
  });

  for (final other in [Day(2026, 12, 25), Day(2026, 12, 30)]) {
    test('is null on $other and comes back with the day', () async {
      select('t1');

      open(other);
      expect(container.read(selectedCardProvider), isNull);
      await boardLoaded(container);
      expect(container.read(selectedCardProvider), isNull);

      open(_today);
      await boardLoaded(container);
      expect(container.read(selectedCardProvider), sampleTask());
    });
  }

  test('does not come back when another was chosen meanwhile', () async {
    select('t1');
    open(Day(2026, 12, 25));
    select('t2');
    expect(container.read(selectedCardProvider), _onFriday);

    open(_today);

    expect(container.read(selectedCardProvider), isNull);
  });

  test('is null with the heatmap on screen, which has no card', () async {
    container.read(viewActionsProvider).show(AppView.heatmap);
    select('t1');
    await pumpEventQueue();

    expect(container.read(selectedCardProvider), isNull);

    container.read(viewActionsProvider).show(AppView.board);
    select('t1');
    expect(container.read(selectedCardProvider), sampleTask());
  });

  test('is null when the task is deleted', () async {
    select('t1');

    await container.read(tasksRepositoryProvider).delete('t1');
    await pumpEventQueue();

    expect(container.read(selectedCardProvider), isNull);
  });

  test('is null when the task no longer passes the filter', () async {
    container
        .read(boardFilterProvider.notifier)
        .toggle(FilterFacet.status, 'todo');
    select('t1');
    expect(container.read(selectedCardProvider), sampleTask());

    await container
        .read(tasksRepositoryProvider)
        .save(sampleTask().copyWith(status: TaskStatus.doing));
    await pumpEventQueue();

    expect(container.read(selectedTaskProvider), 't1');
    expect(container.read(selectedCardProvider), isNull);
  });
}
