import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/motion/asks_for_less_motion.dart';

import '../../support/platform/run_on.dart';

void main() {
  for (final (name, animations, expected) in [
    ('on', true, false),
    ('off', false, true),
    // Windows did not say.
    ('unknown', null, false),
  ]) {
    test('on Windows, with the animations $name, less motion is asked: '
        '$expected', () {
      runOn(TargetPlatform.windows);

      expect(asksForLessMotion(readAnimations: () => animations), expected);
    });
  }

  for (final platform in [TargetPlatform.linux, TargetPlatform.macOS]) {
    test('on ${platform.name}, Windows is not asked', () {
      runOn(platform);

      expect(
        asksForLessMotion(readAnimations: () => fail('There is no Windows.')),
        isFalse,
      );
    });
  }
}
