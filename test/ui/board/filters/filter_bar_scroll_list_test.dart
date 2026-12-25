import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

import '../../../support/input/has_focus.dart';
import '../../../support/input/scroll_with_two_fingers.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/pump/pump_filter_bar.dart';
import '../../../support/pump/pump_narrow_filter_bar.dart';

final Finder _status = filterButton(FilterFacet.status);

void _expectWholeButton(WidgetTester tester) {
  final button = tester.getRect(_status);
  expect(button.right, lessThanOrEqualTo(narrowRoomEnd - 4));
  expect(tester.getRect(filterList).left, button.left);
}

void main() {
  testWidgets('a click on what is seen of a cut button opens its list and '
      'shows the whole button', (tester) async {
    final shown = await pumpNarrowFilterBar(tester);
    final button = tester.getRect(_status);
    expect(button.left, lessThan(narrowRoomEnd - 8));
    expect(button.right, greaterThan(narrowRoomEnd));

    await tester.tapAt(
      Offset(button.left + 6, button.center.dy),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(shown.asks, ['open status']);
    _expectWholeButton(tester);
  });

  for (final isByKeyboard in [true, false]) {
    testWidgets('a list that is opened from outside, '
        '${isByKeyboard ? 'by a key' : 'with no focus'}, shows its button '
        'first, with no motion', (tester) async {
      final shown = await pumpNarrowFilterBar(tester);

      shown.openFacet.value = (
        facet: FilterFacet.status,
        isByKeyboard: isByKeyboard,
      );
      await tester.pump();
      await tester.pump();

      expect(
        tester.getRect(_status).right,
        lessThanOrEqualTo(narrowRoomEnd - 4),
      );
      await tester.pumpAndSettle();
      expect(filterList, findsOneWidget);
      _expectWholeButton(tester);
    });
  }

  testWidgets('only the scroll of the person closes the list: not the one of '
      'the list, nor the one that the focus makes', (tester) async {
    final many = [
      for (var index = 0; index < 30; index++)
        Category(id: '$index', name: 'nome $index', color: CategoryColor.blue),
    ];
    final shown = await pumpNarrowFilterBar(tester, categories: many);
    shown.openFacet.value = (facet: FilterFacet.category, isByKeyboard: false);
    await tester.pumpAndSettle();
    final first = tester.getRect(filterOption(1));

    await turnWheel(tester, first.center, const Offset(0, 60));
    expect(tester.getRect(filterOption(1)).top, lessThan(first.top));
    shown.search.requestFocus();
    await tester.pumpAndSettle();
    expect(tester.getRect(filterPart('filterLabel')).left, lessThan(16));
    expect(shown.openFacet.value, isNotNull);

    await turnWheel(tester, onNarrowBar, const Offset(0, -60));

    expect(shown.openFacet.value, isNull);
    expect(shown.asks.last, 'close');
  });

  testWidgets('two fingers that roll the line close the list too', (
    tester,
  ) async {
    final shown = await pumpNarrowFilterBar(tester);
    shown.openFacet.value = (facet: FilterFacet.category, isByKeyboard: false);
    await tester.pumpAndSettle();

    await scrollWithTwoFingers(tester, onNarrowBar, pan: const Offset(-90, 0));
    await tester.pumpAndSettle();

    expect(shown.openFacet.value, isNull);
  });

  testWidgets('closing by a scroll lets the focus of the list go, and the line '
      'stays where the person left it', (tester) async {
    final shown = await pumpNarrowFilterBar(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, filterOption(0)), isTrue);

    await turnWheel(tester, onNarrowBar, const Offset(0, 120));

    expect(shown.openFacet.value, isNull);
    expect(hasFocus(tester, filterButton(FilterFacet.category)), isFalse);
    expect(tester.getRect(filterPart('filterLabel')).left, 16 - 120);
  });
}
