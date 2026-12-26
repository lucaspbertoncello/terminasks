import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/arriving_card_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  late ProviderContainer container;

  setUp(() async {
    container = await boardContainer(tasks: [sampleTask(id: 'new')]);
    await boardLoaded(container);
  });

  /// Selects the task `new` and waits for its card, as a command does.
  void expectNew() {
    expect(container.read(arrivingCardProvider), isNull);
    container.read(selectedTaskProvider.notifier).select('new');
    container.read(arrivingCardProvider.notifier).expect('new');
    expect(container.read(arrivingCardProvider), 'new');
  }

  test('waits for the card that was just selected, until it is told to '
      'forget it', () {
    expectNew();

    container.read(arrivingCardProvider.notifier).forget();

    expect(container.read(arrivingCardProvider), isNull);
    expect(container.read(selectedTaskProvider), 'new');
  });

  for (final (name, act) in <(String, void Function(ProviderContainer))>[
    (
      'another day',
      (it) => it.read(openDayProvider.notifier).open(Day(2026, 12, 25)),
    ),
    (
      'another view',
      (it) => it.read(viewProvider.notifier).show(AppView.agenda),
    ),
    (
      'a layer that opens',
      (it) => it.read(openLayerProvider.notifier).open(const HelpLayer()),
    ),
    (
      'another selected card',
      (it) => it.read(selectedTaskProvider.notifier).select('t2'),
    ),
    (
      'another filter',
      (it) => it
          .read(boardFilterProvider.notifier)
          .toggle(FilterFacet.status, 'done'),
    ),
  ]) {
    test('$name forgets it, and it is not waited for later', () {
      expectNew();

      act(container);
      expect(container.read(arrivingCardProvider), isNull);

      container.read(openLayerProvider.notifier).finish();
      container.read(openDayProvider.notifier).open(Day(2026, 12, 24));
      expect(container.read(arrivingCardProvider), isNull);
    });
  }

  test('a task that is deleted is not waited for, and another one that is '
      'deleted changes nothing', () async {
    final actions = container.read(taskActionsProvider);
    expectNew();

    await actions.remove('t2');
    expect(container.read(arrivingCardProvider), 'new');

    await actions.remove('new');
    expect(container.read(arrivingCardProvider), isNull);
  });
}
