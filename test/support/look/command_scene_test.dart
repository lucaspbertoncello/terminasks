import 'package:flutter_test/flutter_test.dart';

import '../oracle/measured_moment.dart';
import 'command_scene.dart';

void main() {
  test('the scene has the moment, the categories, the routines, the tasks and '
      'the notes', () {
    final scene = commandScene();

    expect(scene.now, measuredMoment);
    expect(scene.categories.map((it) => it.id), [
      'cli',
      'tra',
      'est',
      'sau',
      'pes',
    ]);
    expect(scene.unused.name, 'Casa');
    expect(scene.many, hasLength(9));
    expect(scene.many.first.name, 'Categoria de exemplo 1');
    expect(scene.parts, hasLength(8));
    expect(scene.tasks.first.id, 'books');
    expect(scene.book.find('gifts'), isNotNull);
  });
}
