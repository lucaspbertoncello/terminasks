import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';

import '../../../support/cursor/places_of.dart';
import '../../../support/motion/pump_places.dart';

void main() {
  testWidgets('a click lands on what is seen, also out of its slot', (
    tester,
  ) async {
    final clicked = <String>[];
    await slideA(
      tester,
      from: const Offset(0, 300),
      to: const Offset(0, 100),
      clicked: clicked,
    );
    await tester.pump(slideTime * 0.1);
    final seen = placesOf(tester).shownOf('a')!;
    expect(seen.top, greaterThan(150));

    await tester.tapAt(const Offset(50, 125));
    expect(clicked, isEmpty);
    await tester.tapAt(seen.center);
    expect(clicked, ['a']);
  });

  testWidgets('only the place is painted while it slides', (tester) async {
    await slideA(tester, from: const Offset(0, 300), to: Offset.zero);
    final place = tester.renderObject(find.byType(MotionPlace));
    final inside = tester.renderObject(find.byKey(insideOf('a')));
    final painted = <RenderObject>[];
    debugOnProfilePaint = painted.add;
    await tester.pump(slideTime * 0.1);
    debugOnProfilePaint = null;

    expect(painted, contains(place));
    expect(painted, isNot(contains(inside)));
  });

  testWidgets('the screen reader finds it in its slot when it gets there', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await slideA(tester, from: const Offset(0, 300), to: const Offset(0, 100));

    await tester.pump(slideTime);
    await tester.pump(const Duration(milliseconds: 1));

    var at = Matrix4.identity();
    for (
      SemanticsNode? node = tester.getSemantics(find.byKey(insideOf('a')));
      node != null;
      node = node.parent
    ) {
      at = (node.transform ?? Matrix4.identity())..multiply(at);
    }
    expect(MatrixUtils.getAsTranslation(at)?.dy, 100);
    semantics.dispose();
  });
}
