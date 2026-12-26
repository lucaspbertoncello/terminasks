import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/drag/edge_scroll.dart';

import '../../../support/pump/pump_themed.dart';
import '../../../support/pump/pump_week.dart';

const Duration _tenth = Duration(milliseconds: 100);

/// The scroll of 400 px of content in 100, at 100 px from its start.
Future<ScrollPosition> _pumpScroll(WidgetTester tester) async {
  final controller = ScrollController(initialScrollOffset: 100);
  addTearDown(controller.dispose);
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        height: 100,
        child: SingleChildScrollView(
          controller: controller,
          child: const SizedBox(width: 100, height: 400),
        ),
      ),
    ),
  );
  return controller.position;
}

/// Lets [time] go by with the mouse at [place], between the edges 200 and 600.
bool _pass(
  EdgeScroll scroll,
  ScrollPosition position,
  double place, [
  Duration time = _tenth,
]) {
  return scroll.pass(
    time,
    position: position,
    metrics: plainMetrics,
    place: place,
    start: 200,
    end: 600,
  );
}

void main() {
  for (final (place, pixels) in [
    (257.0, 100.0),
    (255.0, 40.0),
    (120.0, 40.0),
    (543.0, 100.0),
    (545.0, 160.0),
    (900.0, 160.0),
  ]) {
    testWidgets('a tenth of a second with the mouse at $place leaves it at '
        '$pixels', (tester) async {
      final position = await _pumpScroll(tester);

      final goesOn = _pass(EdgeScroll(), position, place);

      expect(position.pixels, pixels);
      expect(goesOn, pixels != 100);
    });
  }

  testWidgets('it goes as far in many short frames, on whole pixels', (
    tester,
  ) async {
    final position = await _pumpScroll(tester);
    final scroll = EdgeScroll();

    for (var frame = 0; frame < 14; frame++) {
      _pass(scroll, position, 599, const Duration(microseconds: 6900));
      expect(position.pixels, position.pixels.roundToDouble());
    }

    // 96.6 ms at 600 px each second.
    expect(position.pixels, 158);
  });

  testWidgets('it stops at the end, and says so', (tester) async {
    final position = await _pumpScroll(tester);
    final scroll = EdgeScroll();

    expect(_pass(scroll, position, 599, _tenth * 9), isFalse);

    expect(position.pixels, 300);
  });
}
