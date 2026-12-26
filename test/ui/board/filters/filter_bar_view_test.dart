import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/filter_counts_provider.dart';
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
    book: scene.book,
    filter: filter,
  );
}

/// Clicks on the button of [facet] and waits for its list to open or to close.
Future<void> _clickButton(WidgetTester tester, FilterFacet facet) async {
  await clickOn(tester, filterButton(facet));
  await tester.pump(_listMotion);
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

  testWidgets('nothing is counted for a list that is not open', (tester) async {
    final counted = <FilterFacet>[];
    await pumpDay(
      tester,
      overrides: [
        filterCountsProvider.overrideWith((_, facet) {
          counted.add(facet);
          return const {};
        }),
      ],
    );
    expect(counted, isEmpty);

    await _clickButton(tester, FilterFacet.shift);

    expect(counted, [FilterFacet.shift]);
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
}
