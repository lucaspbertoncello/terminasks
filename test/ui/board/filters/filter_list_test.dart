import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_filter_bar.dart';
import '../../../support/pump/pump_filter_list.dart';

void main() {
  testWidgets('a list opened from outside by the keyboard takes the focus', (
    tester,
  ) async {
    final shown = await pumpFilterBar(tester);

    shown.openFacet.value = (facet: FilterFacet.shift, isByKeyboard: true);
    await tester.pumpAndSettle();

    expect(hasFocus(tester, filterOption(0)), isTrue);
  });

  testWidgets('one opened from outside without the keyboard does not', (
    tester,
  ) async {
    final shown = await pumpFilterBar(tester);

    shown.openFacet.value = (facet: FilterFacet.shift, isByKeyboard: false);
    await tester.pumpAndSettle();

    expect(filterList, findsOneWidget);
    expect(hasFocus(tester, filterOption(0)), isFalse);

    // The keyboard asks for the same list again.
    shown.openFacet.value = (facet: FilterFacet.shift, isByKeyboard: true);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, filterOption(0)), isTrue);
  });

  testWidgets('the arrows walk the list and go around it', (tester) async {
    await openByArrow(tester);

    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
    expect(hasFocus(tester, filterOption(1)), isTrue);
    await pressAndSettle(tester, LogicalKeyboardKey.arrowUp);
    expect(hasFocus(tester, filterOption(0)), isTrue);
    await pressAndSettle(tester, LogicalKeyboardKey.arrowUp);
    expect(hasFocus(tester, filterOption(6)), isTrue);
    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
    expect(hasFocus(tester, filterOption(0)), isTrue);
  });

  testWidgets('a held arrow keeps walking', (tester) async {
    await openByArrow(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(hasFocus(tester, filterOption(2)), isTrue);
  });

  testWidgets('Esc in the list closes it and gives the focus back to the '
      'button', (tester) async {
    final shown = await openByArrow(tester);
    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);

    await pressAndSettle(tester, LogicalKeyboardKey.escape);

    expect(filterList, findsNothing);
    expect(shown.asks.last, 'close');
    expect(hasFocus(tester, filterButton(FilterFacet.category)), isTrue);
  });

  testWidgets('a click outside closes the list and takes the focus nowhere', (
    tester,
  ) async {
    await openByArrow(tester);

    await tester.tapAt(const Offset(1500, 900), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(filterList, findsNothing);
    expect(hasFocus(tester, filterButton(FilterFacet.category)), isFalse);
  });

  testWidgets('a change of the window closes the list and takes the focus '
      'nowhere', (tester) async {
    final shown = await pumpFilterBar(tester);
    shown.openFacet.value = (facet: FilterFacet.shift, isByKeyboard: false);
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(1600, 900);
    await tester.pumpAndSettle();

    expect(filterList, findsNothing);
    expect(hasFocus(tester, filterButton(FilterFacet.shift)), isFalse);
  });

  testWidgets('one with the focus in the list does not give it back to the '
      'button either', (tester) async {
    await openByArrow(tester);

    tester.view.physicalSize = const Size(1600, 900);
    await tester.pumpAndSettle();

    expect(filterList, findsNothing);
    expect(hasFocus(tester, filterButton(FilterFacet.category)), isFalse);
  });

  testWidgets('a click on the search closes the list and writes there', (
    tester,
  ) async {
    final shown = await openByArrow(tester);

    await clickOn(tester, filterPart('search'));
    await tester.pumpAndSettle();

    expect(filterList, findsNothing);
    expect(shown.search.hasFocus, isTrue);
  });

  testWidgets('a list higher than its room scrolls to the option with the '
      'focus', (tester) async {
    await pumpFilterBar(
      tester,
      physicalSize: const Size(980, 640),
      categories: [
        for (var index = 0; index < 20; index++)
          Category(
            id: 'c$index',
            name: 'assunto $index',
            color: CategoryColor.blue,
          ),
      ],
    );
    await clickOn(tester, filterButton(FilterFacet.category));
    await tester.pumpAndSettle();
    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
    bool isInTheList(int index) {
      final list = tester.getRect(filterList);
      final option = tester.getRect(filterOption(index));
      return list.top <= option.top && option.bottom <= list.bottom;
    }

    // Around the start to the last one, and around the end to the first.
    await pressAndSettle(tester, LogicalKeyboardKey.arrowUp);
    expect(hasFocus(tester, filterOption(21)), isTrue);
    expect(isInTheList(21), isTrue);

    await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
    expect(isInTheList(0), isTrue);

    for (var step = 0; step < 18; step++) {
      await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(isInTheList(18), isTrue);
  });

  testWidgets('a list near the side of the window stays inside it', (
    tester,
  ) async {
    await pumpFilterBar(tester, physicalSize: const Size(720, 640));

    await clickOn(tester, filterButton(FilterFacet.status));
    await tester.pumpAndSettle();

    expect(tester.getRect(filterList).right, 712);
  });
}
