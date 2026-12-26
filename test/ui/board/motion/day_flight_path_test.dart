import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/motion/day_flight_path.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

import '../../../support/oracle/oracle_file.dart';

double _number(Object? value) => (value as num).toDouble();

Rect _box(Object? sides) {
  final [left, top, width, height] = (sides as List<Object?>)
      .map(_number)
      .toList();
  return Rect.fromLTWH(left, top, width, height);
}

/// Expects [poseAt] to go through the poses of [flight], which are eleven.
void _expectPoses(
  Map<String, Object?> flight,
  DayFlightPose Function(Rect card, Rect tab, double progress) poseAt,
) {
  final (card, tab) = (_box(flight['card']), _box(flight['tab']));
  final poses = oracleEntries(flight['poses']);
  expect(poses, hasLength(11));

  for (final pose in poses) {
    final (:by, :scale, :degrees, :opacity) = poseAt(
      card,
      tab,
      _number(pose['at']),
    );

    // The curve of Flutter is up to 0.001 away from the one of the browser.
    expect(by.dx, closeTo(_number(pose['x']), 1.5));
    expect(by.dy, closeTo(_number(pose['y']), 1.5));
    expect(scale, closeTo(_number(pose['scale']), 0.002));
    expect(degrees, closeTo(_number(pose['degrees']), 0.01));
    expect(opacity, closeTo(_number(pose['opacity']), 0.002));
  }
}

void main() {
  const motion = TerminalMotion(isReduced: false);
  final file = readOracleFile('motion.json') as Map<String, Object?>;
  final departures = oracleEntries(file['departure']);
  final arrivals = oracleEntries(file['arrival']);

  test('there are two departures and two arrivals of today to compare '
      'with', () {
    expect(departures, hasLength(2));
    expect(arrivals, hasLength(2));
  });

  for (final departure in departures) {
    test('from ${_box(departure['card'])} to the tab in '
        '${_box(departure['tab'])}, a card takes the time of today and goes '
        'through its poses', () {
      expect(motion.flyAway.inMilliseconds, departure['ms']);
      _expectPoses(departure, departurePose);
    });
  }

  for (final arrival in arrivals) {
    test('from the tab in ${_box(arrival['tab'])} to '
        '${_box(arrival['card'])}, a card takes the time of today and goes '
        'through its poses', () {
      expect(motion.flyIn.inMilliseconds, arrival['ms']);
      _expectPoses(arrival, arrivalPose);
    });
  }
}
