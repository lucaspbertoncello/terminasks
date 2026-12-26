import 'package:flutter_test/flutter_test.dart';

import '../../support/sound/sound_moments.dart';
import '../../support/sound/steps/heatmap_steps.dart';
import '../../support/sound/test_moments.dart';

void main() {
  testMomentsInARow('heatmap', heatmapStepsInARow);

  test('every moment of the heatmap that was measured is compared', () {
    expect(
      heatmapStepsInARow.keys,
      unorderedEquals(soundMoments('heatmap').keys),
    );
  });
}
