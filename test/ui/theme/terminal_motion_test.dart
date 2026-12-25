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
    expect(motion.dayIndicator, const Duration(milliseconds: 360));
    expect(motion.dayHover, const Duration(milliseconds: 200));
    expect(motion.columnBorder, const Duration(milliseconds: 200));
    expect(motion.moveArrow, const Duration(milliseconds: 200));
    expect(motion.clearFilters, const Duration(milliseconds: 200));
    expect(motion.expandArrow, const Duration(milliseconds: 200));
    expect(motion.sparkStep, const Duration(milliseconds: 40));
    expect(motion.option, const Duration(milliseconds: 120));
    expect(motion.popover, const Duration(milliseconds: 160));
    expect(motion.toastIn, const Duration(milliseconds: 280));
    expect(motion.toastOut, const Duration(milliseconds: 220));
    expect(motion.blockGround, const Duration(milliseconds: 140));
    expect(motion.blockRing, const Duration(milliseconds: 160));
    expect(motion.boxFill, const Duration(milliseconds: 180));
    expect(motion.gripIn, const Duration(milliseconds: 140));
    expect(motion.checkPop, const Duration(milliseconds: 300));
  });

  test('nothing takes time when motion is reduced', () {
    const motion = TerminalMotion(isReduced: true);

    expect(motion.hover, Duration.zero);
    expect(motion.button, Duration.zero);
    expect(motion.modeGround, Duration.zero);
    expect(motion.toneGround, Duration.zero);
    expect(motion.toneKnob, Duration.zero);
    expect(motion.dayIndicator, Duration.zero);
    expect(motion.dayHover, Duration.zero);
    expect(motion.columnBorder, Duration.zero);
    expect(motion.moveArrow, Duration.zero);
    expect(motion.clearFilters, Duration.zero);
    expect(motion.expandArrow, Duration.zero);
    expect(motion.sparkStep, Duration.zero);
    expect(motion.option, Duration.zero);
    expect(motion.popover, Duration.zero);
    expect(motion.toastIn, Duration.zero);
    expect(motion.toastOut, Duration.zero);
    expect(motion.blockGround, Duration.zero);
    expect(motion.blockRing, Duration.zero);
    expect(motion.boxFill, Duration.zero);
    expect(motion.gripIn, Duration.zero);
    expect(motion.checkPop, Duration.zero);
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
    expect(
      motion.back,
      isA<Cubic>()
          .having((curve) => curve.a, 'a', 0.34)
          .having((curve) => curve.b, 'b', 1.42)
          .having((curve) => curve.c, 'c', 0.64)
          .having((curve) => curve.d, 'd', 1),
    );
  });
}
