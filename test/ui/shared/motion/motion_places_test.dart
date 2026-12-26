import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

import '../../../support/cursor/places_of.dart';
import '../../../support/pump/pump_themed.dart';

/// A place called [name] of [size].
Widget _box(String name, {Size size = const Size(100, 50)}) {
  return MotionPlace(
    name: name,
    child: SizedBox.fromSize(size: size),
  );
}

/// Shows [children] from the top, 20 px from the left of the window and 10
/// from its top.
Future<void> _pump(WidgetTester tester, List<Widget> children) {
  return pumpThemed(
    tester,
    MotionPlaces(
      child: Padding(
        padding: const EdgeInsets.only(left: 20, top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    ),
  );
}

/// Tells whether the place [name] is gone, as heard since this was called.
bool Function() _watchGone(WidgetTester tester, String name) {
  var isGone = false;
  unawaited(placesOf(tester).gone(name).then((_) => isGone = true));
  return () => isGone;
}

void main() {
  testWidgets('tells where a thing is in the window by its name', (
    tester,
  ) async {
    await _pump(tester, [_box('a'), _box('b', size: const Size(30, 40))]);

    final places = placesOf(tester);
    expect(places.slotOf('a'), const Rect.fromLTWH(20, 10, 100, 50));
    expect(places.slotOf('b'), const Rect.fromLTWH(20, 60, 30, 40));
    expect(places.shownOf('b'), places.slotOf('b'));
    expect(places.sizeOf('b'), const Size(30, 40));
    expect(places.slotOf('c'), isNull);
    expect(places.shownOf('c'), isNull);
    expect(places.sizeOf('c'), isNull);
  });

  testWidgets('what left the screen, or has another name, is not found', (
    tester,
  ) async {
    await _pump(tester, [_box('a'), _box('b')]);
    await _pump(tester, [_box('c')]);

    final places = placesOf(tester);
    expect(places.slotOf('a'), isNull);
    expect(places.slotOf('b'), isNull);
    expect(places.slotOf('c'), const Rect.fromLTWH(20, 10, 100, 50));
  });

  // The groups are built from the top: going up, the new one comes before the
  // old one leaves, and going down, after.
  for (final (name, before, after) in [
    ('before', ['x', 'thing'], ['thing', 'x']),
    ('after', ['thing', 'x'], ['x', 'thing']),
  ]) {
    List<Widget> groups(List<String> names) => [
      for (final name in names)
        SizedBox(
          height: 100,
          child: KeyedSubtree(key: ValueKey(name), child: _box(name)),
        ),
    ];

    testWidgets('a name stays with the new one, which came $name the old one '
        'left', (tester) async {
      await _pump(tester, groups(before));

      await _pump(tester, groups(after));

      expect(
        placesOf(tester).slotOf('thing')?.top,
        10 + 100 * after.indexOf('thing'),
      );
    });

    testWidgets('a place whose name was taken by one that came $name it left '
        'is not gone', (tester) async {
      await _pump(tester, groups(before));
      final isGone = _watchGone(tester, 'thing');

      await _pump(tester, groups(after));
      expect(isGone(), isFalse);

      await _pump(tester, []);
      expect(isGone(), isTrue);
    });
  }

  testWidgets('a place is gone when it leaves the screen, and not before', (
    tester,
  ) async {
    await _pump(tester, [_box('a'), _box('b')]);
    final isGone = _watchGone(tester, 'a');
    await tester.pump();
    expect(isGone(), isFalse);

    await _pump(tester, [_box('b')]);

    expect(isGone(), isTrue);
  });

  testWidgets('a name without a place is gone at once', (tester) async {
    await _pump(tester, [_box('a')]);
    final isGone = _watchGone(tester, 'c');

    await tester.idle();

    expect(isGone(), isTrue);
  });

  testWidgets('says that a place changed its size while the window is being '
      'laid out, and not that it only moved', (tester) async {
    await _pump(tester, [_box('a'), _box('b')]);
    final told = <bool>[];
    final box = tester.renderObject(find.byType(MotionPlaces));
    placesOf(tester).resized
        .addListener(() => told.add(box.owner!.debugDoingLayout));

    await _pump(tester, [const SizedBox(height: 5), _box('a'), _box('b')]);
    told.clear();
    await _pump(tester, [const SizedBox(height: 9), _box('a'), _box('b')]);
    expect(placesOf(tester).slotOf('b')?.top, 69);
    // Laid out again, with other room and the same size.
    tester.view.physicalSize = const Size(900, 800);
    await tester.pump();
    expect(told, isEmpty);

    await _pump(tester, [
      const SizedBox(height: 9),
      _box('a', size: const Size(100, 70)),
      _box('b'),
    ]);

    expect(told, [true]);
  });

  testWidgets('what was not laid out yet is not found', (tester) async {
    final found = <Rect?>[];

    await _pump(tester, [
      LayoutBuilder(
        builder: (context, _) {
          found.add(MotionPlaces.maybeOf(context)?.slotOf('below'));
          return const SizedBox(height: 10);
        },
      ),
      _box('below'),
    ]);

    expect(found, [isNull]);
    expect(placesOf(tester).slotOf('below'), isNotNull);
  });

  testWidgets('without the places around it, a place only shows its child', (
    tester,
  ) async {
    await pumpThemed(
      tester,
      Align(alignment: Alignment.topLeft, child: _box('a')),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(MotionPlace)), const Size(100, 50));
    expect(MotionPlaces.maybeOf(tester.element(find.byType(Align))), isNull);
  });

  testWidgets('a place with nothing in it still has a place', (tester) async {
    await _pump(tester, [
      const SizedBox(width: 70, height: 30, child: MotionPlace(name: 'empty')),
    ]);

    expect(
      placesOf(tester).slotOf('empty'),
      const Rect.fromLTWH(20, 10, 70, 30),
    );
  });
}
