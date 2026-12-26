import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';

import '../../../support/fakes/watched_tasks_repository.dart';
import '../../../support/input/click_on.dart';
import '../../../support/look/today_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_filter_bar.dart';
import '../../../support/tasks/sample_task.dart';

/// The app with the tasks and the categories of [todayScene].
Future<ProviderContainer> _pumpScene(
  WidgetTester tester, {
  BoardFilter filter = BoardFilter.empty,
}) {
  final scene = todayScene();
  return pumpDay(
    tester,
    tasks: scene.tasks,
    categories: scene.categories,
    book: scene.book,
    filter: filter,
  );
}

List<String> _announced(WidgetTester tester) {
  return [for (final said in tester.takeAnnouncements()) said.message];
}

void main() {
  testWidgets('there is no count until the day is read', (tester) async {
    final week = StreamController<List<Task>>();
    addTearDown(week.close);
    await pumpDay(
      tester,
      filter: BoardFilter.empty.withText('nothing like it'),
      overrides: [watchedTasksRepository(answer: () => week.stream)],
    );
    expect(filterPart('filterCount'), findsNothing);

    week.add([sampleTask()]);
    await tester.pump();
    await tester.pump();

    expect(
      find.descendant(
        of: filterPart('filterCount'),
        matching: find.text('0 de 1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('each new count is told once', (tester) async {
    final container = await _pumpScene(tester);
    final filter = container.read(boardFilterProvider.notifier);
    expect(_announced(tester), isEmpty);

    filter.toggle(FilterFacet.category, 'pes');
    await tester.pump();
    expect(_announced(tester), hasLength(1));

    filter.toggle(FilterFacet.priority, '3');
    await tester.pump();
    expect(find.text('2 de 12'), findsOneWidget);
    expect(_announced(tester), ['2 de 12']);
  });

  testWidgets('a change of the board that keeps the count is not told', (
    tester,
  ) async {
    final container = await _pumpScene(tester);
    final filter = container.read(boardFilterProvider.notifier);
    filter.search('cei');
    await tester.pump();
    expect(_announced(tester), ['2 de 12']);

    filter.search('ceia');
    await tester.pump();

    expect(find.text('2 de 12'), findsOneWidget);
    expect(_announced(tester), isEmpty);
  });

  testWidgets('the count of another day is told when it comes', (tester) async {
    final container = await _pumpScene(
      tester,
      filter: BoardFilter.empty.toggled(FilterFacet.priority, '3'),
    );

    container.read(openDayProvider.notifier).open(Day(2026, 12, 30));
    await waitForDatabase(tester);

    expect(_announced(tester), ['1 de 1']);
  });

  testWidgets('the filter that was saved is not told when the app opens', (
    tester,
  ) async {
    await _pumpScene(
      tester,
      filter: BoardFilter.empty.toggled(FilterFacet.priority, '3'),
    );

    expect(find.byKey(const ValueKey('filterCount')), findsOneWidget);
    expect(_announced(tester), isEmpty);
  });

  testWidgets('taking the filters away does not tell a count', (tester) async {
    await _pumpScene(tester, filter: BoardFilter.empty.withText('ceia'));

    await clickOn(tester, filterPart('clearFilters'));
    await tester.pump();

    expect(cardPart('essay'), findsOneWidget);
    expect(_announced(tester), ['filtros limpos']);
    await tester.pump(const Duration(seconds: 3));
  });
}
