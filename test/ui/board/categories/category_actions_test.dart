import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

import '../../../support/database/category_scene.dart';
import '../../../support/database/refused_writes.dart';

/// [health] with another name or color.
Category _health({String name = 'Saúde', CategoryColor? color}) {
  return Category(id: 'sau', name: name, color: color ?? health.color);
}

void main() {
  test('create puts it at the end of the list with the first free color, and '
      'gives it', () async {
    final scene = await categoryScene();

    final created = await categoryActions(scene).create(' Jardim ');

    final garden = Category(
      id: 'new1',
      name: 'Jardim',
      color: CategoryColor.cyan,
    );
    expect(created, garden);
    expect(await savedCategories(scene), [house, health, garden]);
    expect(scene.message, isNull);
  });

  test('two asked in a row do not take the same color', () async {
    final scene = await categoryScene();
    final actions = categoryActions(scene);

    final created = await Future.wait([
      actions.create('Jardim'),
      actions.create('Horta'),
    ]);

    expect(
      [for (final one in created) one?.color],
      [CategoryColor.cyan, CategoryColor.yellow],
    );
  });

  test('rename saves the new name, without the spaces around it', () async {
    final scene = await categoryScene();

    expect(await categoryActions(scene).rename('sau', ' Corpo '), isTrue);

    expect(await savedCategories(scene), [house, _health(name: 'Corpo')]);
    expect(scene.message, isNull);
  });

  test('a category may change the case of its own name', () async {
    final scene = await categoryScene();

    expect(await categoryActions(scene).rename('sau', 'SAÚDE'), isTrue);

    expect(await savedCategories(scene), [house, _health(name: 'SAÚDE')]);
    expect(scene.message, isNull);
  });

  test('recolor saves the new color', () async {
    final scene = await categoryScene();

    final isDone = await categoryActions(scene)
        .recolor('sau', CategoryColor.red);

    expect(isDone, isTrue);
    expect(await savedCategories(scene), [
      house,
      _health(color: CategoryColor.red),
    ]);
    expect(scene.message, isNull);
  });

  test('the same name and the same color write nothing', () async {
    final scene = await categoryScene();
    // A write would be refused, and told.
    await refuseWrites(scene.database, 'categories');
    final actions = categoryActions(scene);

    expect(await actions.rename('sau', '  Saúde '), isTrue);
    expect(await actions.recolor('sau', CategoryColor.green), isTrue);

    expect(scene.message, isNull);
  });

  test('delete takes it out of the list', () async {
    final scene = await categoryScene();

    expect(await categoryActions(scene).delete('cas'), isTrue);

    expect(await savedCategories(scene), [health]);
    expect(scene.message, isNull);
  });

  test('each change waits for the writes before, and reads the list only '
      'then', () async {
    final scene = await categoryScene();
    final actions = categoryActions(scene);
    final ahead = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => ahead.future));

    final changes = Future.wait([
      actions.rename('sau', 'Corpo'),
      actions.recolor('sau', CategoryColor.red),
    ]);
    await pumpEventQueue();
    expect(await savedCategories(scene), [house, health]);
    ahead.complete();

    expect(await changes, [true, true]);
    expect(await savedCategories(scene), [
      house,
      _health(name: 'Corpo', color: CategoryColor.red),
    ]);
  });
}
