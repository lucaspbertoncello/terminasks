import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';

import '../cursor/places_of.dart';
import '../pump/pump_cards.dart';
import 'seen_through_fades.dart';

/// Where the top of the card of the task [id] is seen, in the window.
double topOf(WidgetTester tester, String id) {
  return tester.getTopLeft(cardPart(id)).dy;
}

/// Where the layout puts the card of the task [id], in the window.
Rect slotOf(WidgetTester tester, String id) {
  return placesOf(tester).slotOf(placeOfCard(id))!;
}

/// Where the card of the task [id] is seen, in the window, as who moves it from
/// there is told.
Rect shownOf(WidgetTester tester, String id) {
  return placesOf(tester).shownOf(placeOfCard(id))!;
}

/// How much of the card of the task [id] is seen, from 0 to 1.
double opacityOf(WidgetTester tester, String id) {
  return seenThroughFades(tester, cardPart(id));
}
