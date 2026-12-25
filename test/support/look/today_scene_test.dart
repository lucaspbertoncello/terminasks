import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category_color.dart';

import '../oracle/measured_moment.dart';
import 'today_scene.dart';

void main() {
  test('the scene has the moment, the categories and the tasks of today', () {
    final scene = todayScene();

    expect(scene.now, measuredMoment);
    expect(scene.categories, hasLength(5));
    expect(scene.categories.first.color, CategoryColor.blue);
    expect(scene.tasks, hasLength(19));
    expect(scene.tasks.first.id, 'books');
    expect(scene.crowd, hasLength(9));
    expect(scene.crowd.first.id, 'crowd1');
  });
}
