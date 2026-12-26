import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

import '../../support/oracle/oracle_file.dart';

void main() {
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
