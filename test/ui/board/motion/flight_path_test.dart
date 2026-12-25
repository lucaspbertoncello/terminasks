import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/motion/flight_path.dart';

import '../../../support/oracle/oracle_file.dart';

const double _slack = 0.05;

Offset _point(Object? corner) {
  final [x, y] = (corner as List<Object?>).cast<num>();
  return Offset(x.toDouble(), y.toDouble());
}

double _number(Object? value) => (value as num).toDouble();

double _inMilliseconds(Duration time) {
  return time.inMicroseconds / Duration.microsecondsPerMillisecond;
}

void main() {
  final file = readOracleFile('motion.json') as Map<String, Object?>;
  final flights = oracleEntries(file['flight']);

  test('there are five flights of today to compare with', () {
    expect(flights, hasLength(5));
  });

  for (final flight in flights) {
    final (from, to) = (_point(flight['from']), _point(flight['to']));

    test('the flight from $from to $to takes the time of today, and is lifted '
        'for as long', () {
      final time = flightDuration((from - to).distance);

      expect(_inMilliseconds(time), closeTo(_number(flight['ms']), _slack));
      expect(
        _inMilliseconds(time * liftedShare),
        closeTo(_number(flight['liftedMs']), _slack),
      );
    });

    test('the flight from $from to $to goes through the poses of today', () {
      final poses = oracleEntries(flight['poses']);
      expect(poses, hasLength(9));
      for (final pose in poses) {
        final (:at, :scale) = flightPose(from, to, _number(pose['at']));

        expect(at.dx, closeTo(_number(pose['x']), _slack));
        expect(at.dy, closeTo(_number(pose['y']), _slack));
        expect(scale, closeTo(_number(pose['scale']), 0.0001));
      }
    });
  }

  test('between two of its 33 poses the way is straight, as in a browser', () {
    final (from, to) = (const Offset(29, 880), const Offset(1457, 264));
    final before = flightPose(from, to, 12 / 32);
    final after = flightPose(from, to, 13 / 32);

    final between = flightPose(from, to, 12.25 / 32);

    expect(
      between.at,
      offsetMoreOrLessEquals(Offset.lerp(before.at, after.at, 0.25)!),
    );
    expect(
      between.scale,
      moreOrLessEquals(lerpDouble(before.scale, after.scale, 0.25)!),
    );
  });
}
