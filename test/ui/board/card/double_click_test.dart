import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/card/double_click.dart';

const Offset _place = Offset(40, 30);

void main() {
  for (final (:wait, :isDouble) in [
    (wait: 490, isDouble: true),
    (wait: 510, isDouble: false),
  ]) {
    testWidgets('a press $wait ms after the first one is '
        '${isDouble ? 'the second' : 'another first'}', (tester) async {
      final clicks = _clicks();
      expect(_click(clicks, _place), isFalse);

      await tester.pump(Duration(milliseconds: wait));

      expect(_click(clicks, _place), isDouble);
    });
  }

  for (final (:away, :isDouble) in [
    (away: const Offset(2, -2), isDouble: true),
    (away: const Offset(3, 0), isDouble: false),
    (away: const Offset(0, -3), isDouble: false),
  ]) {
    testWidgets('a press $away away from the first one is '
        '${isDouble ? 'the second' : 'another first'}', (tester) async {
      final clicks = _clicks();
      _click(clicks, _place);

      expect(_click(clicks, _place + away), isDouble);
    });
  }

  testWidgets('a press that did not become a click is not the first of two', (
    tester,
  ) async {
    final clicks = _clicks()..press(_place);

    clicks.cancel();

    expect(_click(clicks, _place), isFalse);
    expect(_click(clicks, _place), isTrue);
  });

  testWidgets('of three clicks only the second counts, and the fourth is '
      'second again', (tester) async {
    final clicks = _clicks();

    expect(
      [for (var count = 0; count < 4; count++) _click(clicks, _place)],
      [false, true, false, true],
    );
  });

  testWidgets('the time runs from the press, however long it is held', (
    tester,
  ) async {
    final clicks = _clicks()..press(_place);
    await tester.pump(const Duration(milliseconds: 510));
    expect(clicks.release(), isFalse);

    expect(_click(clicks, _place), isFalse);
  });

  testWidgets('the second press counts, however long it is held', (
    tester,
  ) async {
    final clicks = _clicks();
    _click(clicks, _place);
    clicks.press(_place);
    await tester.pump(const Duration(seconds: 1));

    expect(clicks.release(), isTrue);
  });

  testWidgets('a press that did not become a click is not the first', (
    tester,
  ) async {
    final clicks = _clicks()..press(_place);

    expect(_click(clicks, _place), isFalse);
  });
}

DoubleClick _clicks() {
  final clicks = DoubleClick();
  addTearDown(clicks.dispose);
  return clicks;
}

bool _click(DoubleClick clicks, Offset place) {
  clicks.press(place);
  return clicks.release();
}
