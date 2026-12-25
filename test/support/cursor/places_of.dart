import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

/// The places of what is on the screen.
MotionPlacesState placesOf(WidgetTester tester) {
  return tester.state<MotionPlacesState>(find.byType(MotionPlaces));
}
