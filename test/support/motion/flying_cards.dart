import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/columns/board_columns.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/motion/card_flights_layer.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

import '../cursor/places_of.dart';
import '../pump/pump_cards.dart';
import 'seen_through_fades.dart';

/// Longer than any flight, and than what comes after it.
const Duration wholeFlight = Duration(seconds: 2);

const Duration _step = Duration(milliseconds: 20);

/// The copy of the card of the task [id] that is in the air.
Finder flyingCopy(String id) {
  return find.descendant(
    of: find.byType(CardFlightsLayer),
    matching: find.byKey(ValueKey('card:$id')),
  );
}

/// Where the copy of the task [id] is seen, in the window, as who moves it from
/// there is told.
Rect copyOf(WidgetTester tester, String id) {
  return placesOf(tester).shownOf(placeOfFlight(id))!;
}

/// Lets time go on until the copy of the task [id] lands.
Future<void> landCopy(WidgetTester tester, String id) async {
  while (flyingCopy(id).evaluate().isNotEmpty) {
    await tester.pump(_step);
  }
}

/// Whether the card [shown] has its place and is not drawn in it.
bool isVeiled(WidgetTester tester, Finder shown) {
  return tester
      .widgetList<Visibility>(
        find.ancestor(of: shown, matching: find.byType(Visibility)),
      )
      .any((veil) => !veil.visible);
}

/// Expects no trip under way, no copy in the air and every card of the board to
/// be seen whole.
void expectAllLanded(WidgetTester tester, ProviderContainer container) {
  expect(container.read(taskTripsProvider), isEmpty);
  expect(container.read(cardFlightsProvider), isEmpty);
  final cards = find.descendant(
    of: find.byType(BoardColumns),
    matching: find.byType(TaskCardView),
  );
  for (final card in tester.widgetList<TaskCardView>(cards)) {
    final shown = cardPart(card.task.id);
    expect(isVeiled(tester, shown), isFalse, reason: card.task.id);
    expect(seenThroughFades(tester, shown), 1, reason: card.task.id);
  }
}
