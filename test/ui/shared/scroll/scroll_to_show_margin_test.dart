import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/scroll/scroll_to_show.dart';

import '../../../support/pump/pump_themed.dart';

const double _room = 300;
const EdgeInsets _margin = EdgeInsets.only(top: 43, bottom: 2);

/// A card from [top] to [bottom] of the 1000 px that a room of [_room] scrolls.
Future<ScrollPosition> _pump(
  WidgetTester tester, {
  required double top,
  required double bottom,
}) async {
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        height: _room,
        width: 200,
        child: SingleChildScrollView(
          child: SizedBox(
            height: 1000,
            child: Stack(
              children: [
                Positioned(
                  top: top,
                  height: bottom - top,
                  width: 200,
                  child: const SizedBox(key: ValueKey('card')),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return Scrollable.of(_card(tester)).position;
}

Element _card(WidgetTester tester) {
  return tester.element(find.byKey(const ValueKey('card')));
}

void main() {
  for (final (name, top, bottom, from, to) in [
    ('above goes below the margin', 400.0, 450.0, 380.0, 357.0),
    ('below stops at the margin', 400.0, 450.0, 0.0, 152.0),
    ('in sight with its margin stays', 400.0, 450.0, 300.0, 300.0),
    ('that does not fit shows its beginning', 400.0, 700.0, 0.0, 357.0),
    ('at the start goes no further than it', 20.0, 60.0, 50.0, 0.0),
    ('at the end goes no further than it', 950.0, 1000.0, 0.0, 700.0),
  ]) {
    for (final duration in [Duration.zero, const Duration(milliseconds: 200)]) {
      testWidgets('a card $name, in ${duration.inMilliseconds} ms', (
        tester,
      ) async {
        final position = await _pump(tester, top: top, bottom: bottom);
        position.jumpTo(from);
        await tester.pump();

        unawaited(
          scrollToShow(_card(tester), duration: duration, margin: _margin),
        );
        await tester.pump();
        await tester.pump(duration);

        expect(position.pixels, to);
        await tester.pumpAndSettle();
        expect(position.pixels, to);
      });
    }
  }
}
