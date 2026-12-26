import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/sample_task.dart';

final BoardFilter _plants = BoardFilter.empty.withText('plantas');

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  BoardFilter filter = BoardFilter.empty,
}) {
  return pumpDay(tester, tasks: [sampleTask()], filter: filter);
}

EditableText _search(WidgetTester tester) {
  return tester.widget<EditableText>(find.byType(EditableText));
}

void main() {
  testWidgets('/ goes to the search, with its text selected', (tester) async {
    await _pump(tester, filter: _plants);

    expect(await pressCharacter(tester, '/'), isTrue);
    await tester.pump();

    final EditableText(:focusNode, :controller) = _search(tester);
    expect(focusNode.hasPrimaryFocus, isTrue);
    expect(controller.text, 'plantas');
    expect(
      controller.selection,
      const TextSelection(baseOffset: 0, extentOffset: 7),
    );
  }, variant: onWindows);

  testWidgets('/ from a selected card finds another word, and Esc gives the '
      'keys back to the board', (tester) async {
    final container = await _pump(tester);
    await pressCharacter(tester, 'j');
    await tester.pump();

    await pressCharacter(tester, '/');
    await tester.pump();
    await writeText(tester, 'xyz');
    expect(cardPart('t1'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(cardPart('t1'), findsOneWidget);
    await pressCharacter(tester, 'j');
    expect(container.read(selectedTaskProvider), 't1');
  }, variant: onWindows);

  testWidgets('f opens the list of the categories, with the focus on its '
      'first option', (tester) async {
    final container = await _pump(tester);

    expect(await pressCharacter(tester, 'f'), isTrue);
    await settleLayer(tester);

    expect(container.read(openFacetProvider)?.facet, FilterFacet.category);
    expect(hasFocus(tester, filterOption(0)), isTrue);
  }, variant: onWindows);

  testWidgets('f takes the focus also to a list that the mouse opened', (
    tester,
  ) async {
    await _pump(tester);
    await clickOn(tester, filterButton(FilterFacet.category));
    await settleLayer(tester);
    expect(hasFocus(tester, filterOption(0)), isFalse);

    await pressCharacter(tester, 'f');
    await settleLayer(tester);

    expect(hasFocus(tester, filterOption(0)), isTrue);
  }, variant: onWindows);

  testWidgets('f again takes the focus back to the list that it opened, and '
      'Space chooses there', (tester) async {
    final container = await _pump(tester);
    await pressCharacter(tester, 'f');
    await settleLayer(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await pressCharacter(tester, 'j');
    await settleLayer(tester);
    expect(hasFocus(tester, cardPart('t1')), isTrue);

    await pressCharacter(tester, 'f');
    await settleLayer(tester);
    expect(hasFocus(tester, filterOption(0)), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settleLayer(tester);

    final filter = container.read(boardFilterProvider);
    expect(filter.chosen(FilterFacet.category), hasLength(1));
    final kept = await tester.runAsync(
      () => container.read(tasksRepositoryProvider).find('t1'),
    );
    expect(kept, sampleTask());
  }, variant: onWindows);

  testWidgets('after j leaves an open list, Esc closes it and the card keeps '
      'the focus', (tester) async {
    await _pump(tester);
    await pressCharacter(tester, 'f');
    await settleLayer(tester);
    await pressCharacter(tester, 'j');
    await settleLayer(tester);
    expect(filterList, findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(filterList, findsNothing);
    expect(hasFocus(tester, cardPart('t1')), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(formBox, findsOneWidget);
  }, variant: onWindows);

  testWidgets('F takes every filter away and closes the list, and the focus '
      'does not go back to a card', (tester) async {
    final container = await _pump(tester);
    await pressCharacter(tester, 'j');
    await pressCharacter(tester, 'f');
    await settleLayer(tester);
    container
        .read(boardFilterProvider.notifier)
        .toggle(FilterFacet.priority, '2');
    await settleLayer(tester);

    expect(await pressCharacter(tester, 'F'), isTrue);
    await settleLayer(tester);

    expect(container.read(boardFilterProvider), BoardFilter.empty);
    expect(filterList, findsNothing);
    expect(container.read(selectedTaskProvider), isNull);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    await pressCharacter(tester, 'j');
    expect(container.read(selectedTaskProvider), 't1');
  }, variant: onWindows);

  testWidgets('F leaves the focus of a button where it is', (tester) async {
    final container = await _pump(tester, filter: _plants);
    await clickOn(tester, filterButton(FilterFacet.category));
    await settleLayer(tester);

    await pressCharacter(tester, 'F');
    await settleLayer(tester);

    expect(container.read(boardFilterProvider), BoardFilter.empty);
    expect(filterList, findsNothing);
    expect(hasFocus(tester, filterButton(FilterFacet.category)), isTrue);
  }, variant: onWindows);

  testWidgets('with no filter, F does nothing, and an open list stays', (
    tester,
  ) async {
    await _pump(tester);
    await pressCharacter(tester, 'f');
    await settleLayer(tester);

    expect(await pressCharacter(tester, 'F'), isTrue);
    await settleLayer(tester);

    expect(hasFocus(tester, filterOption(0)), isTrue);
    expect(find.text('filtros limpos'), findsNothing);
  }, variant: onWindows);
}
