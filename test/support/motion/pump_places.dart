import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

import '../cursor/places_of.dart';
import '../pump/pump_themed.dart';

/// How long a slide of [slideA] takes.
const Duration slideTime = Duration(milliseconds: 320);

/// The size of each place of [pumpPlaces].
const Size placeSize = Size(100, 50);

/// Shows the places of [slots], each one with its corner there. What is in a
/// place is a button that writes its name down in [clicked].
Future<void> pumpPlaces(
  WidgetTester tester,
  Map<String, Offset> slots, {
  List<String>? clicked,
}) {
  return pumpThemed(
    tester,
    MotionPlaces(
      child: Stack(
        children: [
          for (final MapEntry(key: name, value: at) in slots.entries)
            Positioned(
              key: ValueKey(name),
              left: at.dx,
              top: at.dy,
              child: MotionPlace(
                name: name,
                child: RepaintBoundary(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => clicked?.add(name),
                    child: Semantics(
                      label: name,
                      child: SizedBox.fromSize(
                        key: insideOf(name),
                        size: placeSize,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The key of what is in the place [name].
Key insideOf(String name) => ValueKey('inside $name');

/// Where what is in the place [name] is drawn.
Offset drawnAt(WidgetTester tester, String name) {
  return tester.getTopLeft(find.byKey(insideOf(name)));
}

/// Shows `a` in [from] and then in [to], where it slides to in [slideTime].
Future<void> slideA(
  WidgetTester tester, {
  required Offset from,
  required Offset to,
  List<String>? clicked,
}) async {
  await pumpPlaces(tester, {'a': from}, clicked: clicked);
  final places = placesOf(tester);
  places.slide({'a': places.shownOf('a')!}, slideTime);
  await pumpPlaces(tester, {'a': to}, clicked: clicked);
}
