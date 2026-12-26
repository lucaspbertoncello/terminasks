import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/motion/pop_scale.dart';

const Curve _back = Cubic(0.34, 1.42, 0.64, 1);

void main() {
  test('what pops goes from 1.4 to 1, along the curve', () {
    final scale = popScale(_back);

    expect(scale.transform(0), 1.4);
    for (final time in const [0.25, 0.5, 0.9]) {
      expect(
        scale.transform(time),
        closeTo(1.4 - 0.4 * _back.transform(time), 0.000001),
      );
    }
    expect(scale.transform(1), 1);
  });
}
