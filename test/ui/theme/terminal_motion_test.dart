import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

import '../../support/oracle/oracle_file.dart';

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
    expect(motion.calendarIn, const Duration(milliseconds: 240));
    expect(motion.toastIn, const Duration(milliseconds: 280));
    expect(motion.toastOut, const Duration(milliseconds: 220));
    expect(motion.blockGround, const Duration(milliseconds: 140));
    expect(motion.blockRing, const Duration(milliseconds: 160));
    expect(motion.boxFill, const Duration(milliseconds: 180));
    expect(motion.gripIn, const Duration(milliseconds: 140));
    expect(motion.viewSlide, const Duration(milliseconds: 340));
    expect(motion.agendaIn, const Duration(milliseconds: 300));
    expect(motion.cursorSlide, const Duration(milliseconds: 200));
    expect(motion.cursorFade, const Duration(milliseconds: 160));
    expect(motion.keyScroll, const Duration(milliseconds: 100));
    expect(motion.makeRoom, const Duration(milliseconds: 320));
    expect(motion.cardInDelay, const Duration(milliseconds: 140));
    expect(motion.cardIn, const Duration(milliseconds: 440));
    expect(motion.cardOut, const Duration(milliseconds: 200));
    expect(motion.lift, const Duration(milliseconds: 240));
    expect(motion.dragRoom, const Duration(milliseconds: 240));
    expect(motion.drop, const Duration(milliseconds: 280));
    expect(motion.dimColumn, const Duration(milliseconds: 240));
    expect(motion.checkPop, const Duration(milliseconds: 300));
    expect(motion.dayOut, const Duration(milliseconds: 140));
    expect(motion.dayInDelay, const Duration(milliseconds: 130));
    expect(motion.dayIn, const Duration(milliseconds: 380));
    expect(motion.dayInColumnStep, const Duration(milliseconds: 34));
    expect(motion.dayInRowStep, const Duration(milliseconds: 26));
    expect(motion.emptyTextInDelay, const Duration(milliseconds: 80));
    expect(motion.emptyTextIn, const Duration(milliseconds: 320));
    expect(motion.weekIn, const Duration(milliseconds: 320));
    expect(motion.digitIn, const Duration(milliseconds: 240));
    expect(motion.digitInStep, const Duration(milliseconds: 15));
    expect(motion.dateTextInDelay, const Duration(milliseconds: 60));
    expect(motion.dateTextIn, const Duration(milliseconds: 300));
    expect(motion.tabPulse, const Duration(milliseconds: 460));
    expect(motion.flyAway, const Duration(milliseconds: 660));
    expect(motion.cellLight, const Duration(milliseconds: 250));
    expect(motion.cellLine, const Duration(milliseconds: 160));
    expect(motion.cellIn, const Duration(milliseconds: 500));
    expect(motion.cellInStep, const Duration(milliseconds: 11));
    expect(motion.todayBlink, const Duration(milliseconds: 600));
    expect(motion.isReduced, isFalse);
    expect(motion.backdropIn, const Duration(milliseconds: 260));
    expect(motion.backdropOut, const Duration(milliseconds: 220));
    expect(motion.dialogIn, const Duration(milliseconds: 280));
    expect(motion.dialogOut, const Duration(milliseconds: 170));
    expect(motion.helpIn, const Duration(milliseconds: 260));
    expect(motion.panelIn, const Duration(milliseconds: 260));
    expect(motion.pageIn, const Duration(milliseconds: 200));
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
    expect(motion.calendarIn, Duration.zero);
    expect(motion.toastIn, Duration.zero);
    expect(motion.toastOut, Duration.zero);
    expect(motion.blockGround, Duration.zero);
    expect(motion.blockRing, Duration.zero);
    expect(motion.boxFill, Duration.zero);
    expect(motion.gripIn, Duration.zero);
    expect(motion.viewSlide, Duration.zero);
    expect(motion.agendaIn, Duration.zero);
    expect(motion.cursorSlide, Duration.zero);
    expect(motion.cursorFade, Duration.zero);
    expect(motion.keyScroll, Duration.zero);
    expect(motion.makeRoom, Duration.zero);
    expect(motion.cardInDelay, Duration.zero);
    expect(motion.cardIn, Duration.zero);
    expect(motion.cardOut, Duration.zero);
    expect(motion.lift, Duration.zero);
    expect(motion.dragRoom, Duration.zero);
    expect(motion.drop, Duration.zero);
    expect(motion.dimColumn, Duration.zero);
    expect(motion.checkPop, Duration.zero);
    expect(motion.dayOut, Duration.zero);
    expect(motion.dayInDelay, Duration.zero);
    expect(motion.dayIn, Duration.zero);
    expect(motion.dayInColumnStep, Duration.zero);
    expect(motion.dayInRowStep, Duration.zero);
    expect(motion.emptyTextInDelay, Duration.zero);
    expect(motion.emptyTextIn, Duration.zero);
    expect(motion.weekIn, Duration.zero);
    expect(motion.digitIn, Duration.zero);
    expect(motion.digitInStep, Duration.zero);
    expect(motion.dateTextInDelay, Duration.zero);
    expect(motion.dateTextIn, Duration.zero);
    expect(motion.tabPulse, Duration.zero);
    expect(motion.flyAway, Duration.zero);
    expect(motion.cellLight, Duration.zero);
    expect(motion.cellLine, Duration.zero);
    expect(motion.cellIn, Duration.zero);
    expect(motion.cellInStep, Duration.zero);
    expect(motion.todayBlink, Duration.zero);
    expect(motion.isReduced, isTrue);
    expect(motion.backdropIn, Duration.zero);
    expect(motion.backdropOut, Duration.zero);
    expect(motion.dialogIn, Duration.zero);
    expect(motion.dialogOut, Duration.zero);
    expect(motion.helpIn, Duration.zero);
    expect(motion.panelIn, Duration.zero);
    expect(motion.pageIn, Duration.zero);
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
    expect(motion.glide, _isCubic(0.16, 1, 0.3, 1));
    expect(motion.follow, _isCubic(0.2, 0.8, 0.2, 1));
    expect(motion.leave, _isCubic(0.4, 0, 1, 1));
    expect(motion.back, _isCubic(0.34, 1.42, 0.64, 1));
    expect(motion.away, _isCubic(0.5, 0, 0.35, 1));
  });

  test('what glides, what leaves, what jumps back and what flies away goes '
      'along the way as in the browser', () {
    const motion = TerminalMotion(isReduced: false);
    final file = readOracleFile('motion.json') as Map<String, Object?>;
    final measured = {
      for (final curve in oracleEntries(file['curves']))
        curve['name']: (curve['values'] as List<Object?>).cast<num>(),
    };

    for (final (name, curve) in [
      ('out', motion.glide),
      ('in', motion.leave),
      ('back', motion.back),
      ('away', motion.away),
    ]) {
      final values = measured[name]!;
      expect(values, hasLength(11));
      for (final (tenth, value) in values.indexed) {
        expect(curve.transform(tenth / 10), closeTo(value, 0.002));
      }
    }
  });
}

Matcher _isCubic(double a, double b, double c, double d) {
  return isA<Cubic>()
      .having((curve) => curve.a, 'a', a)
      .having((curve) => curve.b, 'b', b)
      .having((curve) => curve.c, 'c', c)
      .having((curve) => curve.d, 'd', d);
}
