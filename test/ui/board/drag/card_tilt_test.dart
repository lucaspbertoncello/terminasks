import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/drag/card_tilt.dart';

const Duration _second = Duration(seconds: 1);

void main() {
  test('each move takes 40% of its way, and keeps 60% of the speed', () {
    final tilt = CardTilt()..push(10);
    expect(tilt.degrees, closeTo(0.12 * 4, 1e-9));

    tilt.push(-20);
    expect(tilt.degrees, closeTo(0.12 * (4 * 0.6 - 8), 1e-9));
  });

  test('it never tilts more than 5 degrees', () {
    expect((CardTilt()..push(900)).degrees, 5);
    expect((CardTilt()..push(-900)).degrees, -5);
  });

  test('it loses 14% at each sixtieth of a second, whatever the rate of the '
      'screen', () {
    final slow = CardTilt()..push(50);
    final fast = CardTilt()..push(50);

    slow.pass(_second * (1 / 10));
    for (var frame = 0; frame < 12; frame++) {
      fast.pass(_second * (1 / 120));
    }

    const expected = 0.12 * 20 * 0.86 * 0.86 * 0.86 * 0.86 * 0.86 * 0.86;
    expect(slow.degrees, closeTo(expected, 1e-3));
    expect(fast.degrees, closeTo(slow.degrees, 1e-3));
  });

  test('it is straight again within a second', () {
    final tilt = CardTilt()..push(900);
    expect(tilt.isStraight, isFalse);

    tilt.pass(_second);

    expect(tilt.isStraight, isTrue);
  });
}
