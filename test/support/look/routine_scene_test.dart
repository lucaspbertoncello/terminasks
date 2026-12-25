import 'package:flutter_test/flutter_test.dart';

import '../oracle/measured_moment.dart';
import 'routine_scene.dart';

void main() {
  test('the scene has the moment, the categories, the routines and what was '
      'saved of the week', () {
    final scene = routineScene();

    expect(scene.now, measuredMoment);
    expect(scene.categories, hasLength(5));
    expect(scene.parts.map((part) => part.routineId), [
      'plants',
      'reading',
      'gym',
      'trash',
      'bed',
    ]);
    expect(scene.tasks, hasLength(17));
    expect(scene.tasks.first.id, 'books');
    expect(scene.removed, {'reading@2026-12-22'});
  });
}
