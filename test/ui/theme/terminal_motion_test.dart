import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

void main() {
  test('each movement has its duration', () {
    const motion = TerminalMotion(isReduced: false);

    expect(motion.hover, const Duration(milliseconds: 140));
    expect(motion.button, const Duration(milliseconds: 160));
    expect(motion.modeGround, const Duration(milliseconds: 200));
    expect(motion.toneGround, const Duration(milliseconds: 300));
    expect(motion.toneKnob, const Duration(milliseconds: 320));
  });

  test('nothing takes time when motion is reduced', () {
    const motion = TerminalMotion(isReduced: true);

    expect(motion.hover, Duration.zero);
    expect(motion.button, Duration.zero);
    expect(motion.modeGround, Duration.zero);
    expect(motion.toneGround, Duration.zero);
    expect(motion.toneKnob, Duration.zero);
  });

  test('the curves are the ones of today', () {
    const motion = TerminalMotion(isReduced: false);

    expect(motion.soft, Curves.ease);
    expect(
      motion.glide,
      isA<Cubic>()
          .having((curve) => curve.a, 'a', 0.16)
          .having((curve) => curve.b, 'b', 1)
          .having((curve) => curve.c, 'c', 0.3)
          .having((curve) => curve.d, 'd', 1),
    );
  });
}
