import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/look/today_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_filter_bar.dart';

/// Longer than the list takes to open or to close.
const Duration _listMotion = Duration(seconds: 1);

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
    filter: filter,
  );
}

/// Clicks on the button of [facet] and waits for its list to open or to close.
Future<void> _clickButton(WidgetTester tester, FilterFacet facet) async {
  await clickOn(tester, filterButton(facet));
  await tester.pump(_listMotion);
}

List<String> _announced(WidgetTester tester) {
  return [for (final said in tester.takeAnnouncements()) said.message];
}

void main() {
  testWidgets('the options of the open list filter the board', (tester) async {
    final container = await _pumpScene(tester);

    await _clickButton(tester, FilterFacet.category);
    expect(container.read(openFacetProvider)?.facet, FilterFacet.category);
    await clickOn(tester, filterOption(5));
    await tester.pump();

    expect(container.read(boardFilterProvider).chosen(FilterFacet.category), {
      'pes',
    });
    expect(cardPart('books'), findsOneWidget);
    expect(cardPart('essay'), findsNothing);
  });

  testWidgets('each option has what it would bring to the day', (tester) async {
    final container = await _pumpScene(tester);

    container.read(openFacetProvider.notifier).open(FilterFacet.status);
    await tester.pump(_listMotion);

    for (final (index, count) in ['2', '5', '2', '3'].indexed) {
      expect(
        find.descendant(
          of: filterOption(index + 1),
          matching: find.text(count),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('a list opened by the keyboard takes the focus to its first '
      'option', (tester) async {
    final container = await _pumpScene(tester);

    container
        .read(openFacetProvider.notifier)
        .open(FilterFacet.priority, isByKeyboard: true);
    await tester.pump(_listMotion);

    expect(hasFocus(tester, filterOption(0)), isTrue);
  });

  testWidgets('a second click on a button closes its list', (tester) async {
    final container = await _pumpScene(tester);
    await _clickButton(tester, FilterFacet.status);
    expect(filterList, findsOneWidget);

    await _clickButton(tester, FilterFacet.status);

    expect(container.read(openFacetProvider), isNull);
    expect(filterList, findsNothing);
  });

  testWidgets('arrow down on a button opens its list at the first option', (
    tester,
  ) async {
    await _pumpScene(tester);
    // Opened and closed, the button keeps the focus.
    await _clickButton(tester, FilterFacet.status);
    await _clickButton(tester, FilterFacet.status);
    expect(hasFocus(tester, filterButton(FilterFacet.status)), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump(_listMotion);

    expect(hasFocus(tester, filterOption(0)), isTrue);
  });

  testWidgets('the first option clears its facet and leaves the others', (
    tester,
  ) async {
    final others = BoardFilter.empty
        .toggled(FilterFacet.priority, '3')
        .withText('a');
    final container = await _pumpScene(
      tester,
      filter: others.toggled(FilterFacet.category, 'pes'),
    );

    await _clickButton(tester, FilterFacet.category);
    await clickOn(tester, filterOption(0));
    await tester.pump();

    expect(container.read(boardFilterProvider), others);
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
