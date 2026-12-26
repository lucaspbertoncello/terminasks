import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_look.dart';
import '../../../support/look/today_look.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_filter_bar.dart';

/// Whether the part [path] belongs to the bar or to its list.
bool _isOfTheBar(String path) {
  return path.startsWith('filter') ||
      path.startsWith('search') ||
      path.startsWith('clearFilters');
}

Future<void> _pumpBar(
  WidgetTester tester,
  TodayLook look,
  ShownFilterBar shown,
  Tone tone,
) {
  return pumpLook(
    tester,
    look,
    testFilterBar(shown),
    at: Rect.fromLTRB(16, 177, look.window.width, 213),
    tone: tone,
    fills: true,
  );
}

Future<List<String>> _differences(
  WidgetTester tester,
  TodayLook look,
  Tone tone, {
  bool Function(String path) covers = _isOfTheBar,
}) {
  return lookDifferences(tester, look, tone: tone, covers: covers);
}

void main() {
  for (final tone in Tone.values) {
    testWidgets('is the one of today, in ${tone.code}', (tester) async {
      final look = TodayLook.read('board');
      await _pumpBar(tester, look, newFilterBar(), tone);

      expect(await _differences(tester, look, tone), isEmpty);
    }, variant: onWindows);

    testWidgets('in the smallest window is the one of today, '
        'in ${tone.code}', (tester) async {
      final look = TodayLook.read('boardSmallest');
      await _pumpBar(tester, look, newFilterBar(), tone);

      expect(
        await _differences(
          tester,
          look,
          tone,
          // Today's app has it under the switcher, which hides part of it.
          covers: (path) => _isOfTheBar(path) && path != 'search/key',
        ),
        isEmpty,
      );
    }, variant: onWindows);

    testWidgets('with choices and the categories open is the one of today, '
        'in ${tone.code}', (tester) async {
      final look = TodayLook.read('filters');
      final filter = BoardFilter.empty
          .toggled(FilterFacet.category, 'pes')
          .toggled(FilterFacet.priority, '3');
      await _pumpBar(
        tester,
        look,
        newFilterBar(
          filter: filter,
          openFacet: (facet: FilterFacet.category, isByKeyboard: false),
        ),
        tone,
      );
      await tester.pumpAndSettle();
      // The mouse is on `+pessoal`, the option that was chosen last.
      final mouse = await addMouse(tester);
      await mouse.moveTo(tester.getCenter(filterOption(5)));
      await tester.pumpAndSettle();

      expect(await _differences(tester, look, tone), isEmpty);
    }, variant: onWindows);

    testWidgets('looking for what no task has is the one of today, '
        'in ${tone.code}', (tester) async {
      final look = TodayLook.read('noMatch');
      final shown = newFilterBar(filter: BoardFilter.empty.withText('xyz'));
      await _pumpBar(tester, look, shown, tone);
      shown.search.requestFocus();
      await tester.pumpAndSettle();

      expect(await _differences(tester, look, tone), isEmpty);
    }, variant: onWindows);

    testWidgets('a button under the mouse is the one of today, '
        'in ${tone.code}', (tester) async {
      final look = TodayLook.read('hover');
      await _pumpBar(tester, look, newFilterBar(), tone);
      final mouse = await addMouse(tester);
      await mouse.moveTo(tester.getCenter(filterButton(FilterFacet.category)));
      await tester.pumpAndSettle();

      expect(
        await _differences(
          tester,
          look,
          tone,
          covers: (path) => path.startsWith('filter:category'),
        ),
        isEmpty,
      );
    }, variant: onWindows);
  }

  test('every part of the bar was compared', () {
    int count(String state) {
      return TodayLook.read(state).parts.keys.where(_isOfTheBar).length;
    }

    expect(count('board'), 22);
    expect(count('boardSmallest'), 21);
    expect(count('filters'), 51);
    expect(count('noMatch'), 23);
  });
}
