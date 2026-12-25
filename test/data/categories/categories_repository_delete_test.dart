import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/save_parts.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

final Category _plants = Category(
  id: 'c1',
  name: 'Plantas',
  color: CategoryColor.green,
);

final Category _house = Category(
  id: 'c2',
  name: 'Casa',
  color: CategoryColor.blue,
);

void main() {
  late AppDatabase database;
  late CategoriesRepository categories;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    categories = CategoriesRepository(database, now: () => savedMoment);
    await database.customStatement('DELETE FROM categories');
    await categories.add(_plants);
    await categories.add(_house);
  });
  tearDown(() => database.close());

  test('delete takes the category out of the tasks and of the fixed tasks, and '
      'tells who watches the three', () async {
    final tasks = TasksRepository(database, now: () => savedMoment);
    final routines = RoutinesRepository(database, now: () => savedMoment);
    await saveParts(database, [samplePart()], now: () => savedMoment);
    // A day that has passed, done, and one of today of another category.
    await tasks.add(
      sampleTask().copyWith(
        day: Day(2026, 11, 20),
        status: TaskStatus.done,
        doneOnDay: () => Day(2026, 11, 20),
        categoryId: () => 'c1',
      ),
    );
    await tasks.add(sampleTask(id: 't2').copyWith(categoryId: () => 'c2'));

    final seenList = StreamIterator(categories.watchAll());
    final seenParts = StreamIterator(routines.watchParts());
    final seenTasks = StreamIterator(
      tasks.watchBetween(Day(2026, 11, 20), Day(2026, 12, 24)),
    );
    addTearDown(seenList.cancel);
    addTearDown(seenParts.cancel);
    addTearDown(seenTasks.cancel);

    Future<Map<String, String?>> categoryOfTasks() async {
      expect(await seenTasks.moveNext(), isTrue);
      return {
        for (final task in seenTasks.current)
          if (['t1', 't2', 'r1@2026-12-24'].contains(task.id))
            task.id: task.categoryId,
      };
    }

    Future<List<String?>> categoryOfParts() async {
      expect(await seenParts.moveNext(), isTrue);
      return [for (final part in seenParts.current) part.content.categoryId];
    }

    expect(await seenList.moveNext(), isTrue);
    expect(seenList.current, [_plants, _house]);
    expect(await categoryOfParts(), ['c1']);
    expect(await categoryOfTasks(), {
      't1': 'c1',
      't2': 'c2',
      'r1@2026-12-24': 'c1',
    });

    await categories.delete('c1');

    expect(await seenList.moveNext(), isTrue);
    expect(seenList.current, [_house]);
    expect(await categoryOfParts(), [null]);
    expect(await categoryOfTasks(), {
      't1': null,
      't2': 'c2',
      'r1@2026-12-24': null,
    });
  });
}
