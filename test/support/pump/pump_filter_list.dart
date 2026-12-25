import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';

import '../input/click_on.dart';
import 'pump_filter_bar.dart';

/// Opens the list of the categories with the mouse and goes into it with the
/// arrow.
Future<ShownFilterBar> openByArrow(WidgetTester tester) async {
  final shown = await pumpFilterBar(tester);
  await clickOn(tester, filterButton(FilterFacet.category));
  await tester.pumpAndSettle();
  await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
  return shown;
}

/// Presses [key] and waits for what it moves.
Future<void> pressAndSettle(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}
