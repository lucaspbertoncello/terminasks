import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/motion/card_exit.dart';

import '../../../support/motion/seen_through_fades.dart';
import '../../../support/pump/pump_themed.dart';

const Duration _time = Duration(milliseconds: 200);
const Curve _leave = Cubic(0.4, 0, 1, 1);

const Rect _place = Rect.fromLTWH(50, 100, 400, 100);
final Finder _card = find.byKey(const ValueKey('card'));

/// A card in [_place] with [focus] on it, beside something with [other]. What
/// happens to the card goes to [told]: `click` or `gone`.
Future<void> _pump(
  WidgetTester tester, {
  required bool isLeaving,
  bool isSettled = false,
  List<String>? told,
  FocusNode? focus,
  FocusNode? other,
}) {
  return pumpThemed(
    tester,
    Stack(
      children: [
        Focus(focusNode: other, child: const SizedBox(width: 10, height: 10)),
        Positioned.fromRect(
          rect: _place,
          child: CardExit(
            isLeaving: isLeaving,
            isSettled: isSettled,
            onGone: () => told?.add('gone'),
            child: Focus(
              focusNode: focus,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => told?.add('click'),
                child: const SizedBox(key: ValueKey('card')),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Expects the card to be [way] of the way out.
void _expectLeft(WidgetTester tester, double way) {
  final gone = _leave.transform(way);
  final scale = 1 - 0.04 * gone;
  expect(
    tester.getRect(_card),
    rectMoreOrLessEquals(
      Rect.fromCenter(
        center: _place.center,
        width: _place.width * scale,
        height: _place.height * scale,
      ),
      epsilon: 0.01,
    ),
  );
  expect(seenThroughFades(tester, _card), closeTo(1 - gone, 0.001));
}

void main() {
  testWidgets('a card that stays is whole, and takes the mouse', (
    tester,
  ) async {
    final told = <String>[];
    await _pump(tester, isLeaving: false, told: told);

    _expectLeft(tester, 0);
    await tester.tapAt(_place.center);
    expect(told, ['click']);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card leaves in 200 ms, down to 0.96 of its size, and tells '
      'once that it is gone', (tester) async {
    final told = <String>[];
    await _pump(tester, isLeaving: false, told: told);

    await _pump(tester, isLeaving: true, told: told);
    _expectLeft(tester, 0);
    for (final way in [0.25, 0.5, 0.75, 1.0]) {
      await tester.pump(_time * 0.25);
      _expectLeft(tester, way);
      expect(told, isEmpty);
    }
    await tester.pump(const Duration(milliseconds: 1));

    expect(told, ['gone']);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card that is leaving does not take the mouse', (tester) async {
    final told = <String>[];
    await _pump(tester, isLeaving: false, told: told);

    await _pump(tester, isLeaving: true, told: told);
    await tester.tapAt(_place.center);

    expect(told, isEmpty);
  });

  testWidgets('a card that comes back while it leaves does it from how it is '
      'seen, and is not gone', (tester) async {
    final told = <String>[];
    await _pump(tester, isLeaving: false, told: told);
    await _pump(tester, isLeaving: true, told: told);
    await tester.pump(_time * 0.75);

    await _pump(tester, isLeaving: false, told: told);
    _expectLeft(tester, 0.75);
    await tester.pump(_time * 0.25);
    _expectLeft(tester, 0.5);
    await tester.pump(_time);

    _expectLeft(tester, 0);
    expect(told, isEmpty);
    await tester.tapAt(_place.center);
    expect(told, ['click']);
  });

  testWidgets('a card that settles while it comes back is whole at once', (
    tester,
  ) async {
    await _pump(tester, isLeaving: false);
    await _pump(tester, isLeaving: true);
    await tester.pump(_time * 0.75);

    await _pump(tester, isLeaving: false, isSettled: true);

    _expectLeft(tester, 0);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a card that leaves lets the focus go, and not to what had it '
      'before', (tester) async {
    final (focus, other) = (FocusNode(), FocusNode());
    addTearDown(focus.dispose);
    addTearDown(other.dispose);
    await _pump(tester, isLeaving: false, focus: focus, other: other);
    other.requestFocus();
    await tester.pump();
    focus.requestFocus();
    await tester.pump();
    final scope = focus.enclosingScope;

    await _pump(tester, isLeaving: true, focus: focus, other: other);
    await tester.pump();

    expect(FocusManager.instance.primaryFocus, scope);
    focus.requestFocus();
    await tester.pump();
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('a card that leaves takes the focus from nobody else', (
    tester,
  ) async {
    final other = FocusNode();
    addTearDown(other.dispose);
    await _pump(tester, isLeaving: false, other: other);
    other.requestFocus();
    await tester.pump();

    await _pump(tester, isLeaving: true, other: other);
    await tester.pump();

    expect(other.hasFocus, isTrue);
  });
}
