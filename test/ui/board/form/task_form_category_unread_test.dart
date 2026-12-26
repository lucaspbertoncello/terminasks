import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';

/// The form of the whole routine `r1`, whose category is `c1`, with the
/// categories given by [categories] in the place of the ones that are read.
///
/// Without them the board does not load: the form waits for the routines only.
Future<FormScene> _whole(Stream<List<Category>> Function() categories) {
  return FormScene.of(
    const [],
    target: const RoutineTarget('r1'),
    parts: [samplePart()],
    categories: [waterCategory],
    awaitsBoard: false,
    beforeOpening: (board) async {
      board.listen(routinePartsProvider, (_, _) {});
      board.listen(categoriesProvider, (_, _) {}, onError: (_, _) {});
      await board.read(routinePartsProvider.future);
      await pumpEventQueue();
    },
    overrides: [categoriesProvider.overrideWith((_) => categories())],
  );
}

Future<String?> _savedCategory(FormScene scene) async {
  expect(await scene.form.save(), TaskFormOutcome.saved);
  final parts = await readParts(scene.board.database);
  parts.sort((one, other) => one.sinceDay.compareTo(other.sinceDay));
  return parts.last.content.categoryId;
}

void main() {
  for (final (name, categories)
      in <(String, Stream<List<Category>> Function())>[
        ('not read yet', () => const Stream.empty()),
        ('in error', () => Stream.error(StateError('unread'))),
      ]) {
    test('with the categories $name, saving keeps the one of the '
        'routine', () async {
      final scene = await _whole(categories);
      scene.form.setTitle('Podar');

      expect(await _savedCategory(scene), 'c1');
    });

    test('with the categories $name, choosing none takes it away', () async {
      final scene = await _whole(categories);
      scene.form.setCategory(null);

      expect(await _savedCategory(scene), isNull);
    });
  }

  test('a category that the list read does not have counts as none', () async {
    final scene = await _whole(() => Stream.value(const []));
    scene.form.setTitle('Podar');

    expect(await _savedCategory(scene), isNull);
  });
}
