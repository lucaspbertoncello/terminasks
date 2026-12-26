import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

import '../../support/oracle/oracle_file.dart';

/// The times of the day that turns on the screen, in their order.
List<Duration> _timesOf(TerminalMotion motion) {
  return [
    motion.flyAwayStep,
    motion.flyInDelay,
    motion.flyIn,
    motion.flyInStep,
    motion.lateRing,
  ];
}

void main() {
  test('the turn of the day takes the times of today', () {
    const motion = TerminalMotion(isReduced: false);

    expect(
      [for (final time in _timesOf(motion)) time.inMilliseconds],
      [55, 260, 640, 70, 900],
    );
  });

  test('with motion reduced the turn of the day takes no time', () {
    const motion = TerminalMotion(isReduced: true);

    expect(_timesOf(motion).toSet(), {Duration.zero});
  });

  test('what arrives from another day goes along the way as in the '
      'browser', () {
    const motion = TerminalMotion(isReduced: false);
    final file = readOracleFile('motion.json') as Map<String, Object?>;
    final arrive = oracleEntries(file['curves'])
        .singleWhere((curve) => curve['name'] == 'arrive');
    final values = (arrive['values'] as List<Object?>).cast<num>();

    expect(
      motion.arrive,
      isA<Cubic>()
          .having((curve) => curve.a, 'a', 0.2)
          .having((curve) => curve.b, 'b', 0.8)
          .having((curve) => curve.c, 'c', 0.3)
          .having((curve) => curve.d, 'd', 1),
    );
    expect(values, hasLength(11));
    for (final (tenth, value) in values.indexed) {
      expect(motion.arrive.transform(tenth / 10), closeTo(value, 0.002));
    }
  });
}
