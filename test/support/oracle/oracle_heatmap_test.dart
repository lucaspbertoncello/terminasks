import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/occurrence.dart';

import 'oracle_heat_tasks.dart';
import 'oracle_heatmap.dart';

void main() {
  final tasks = oracleHeatTasks();
  final store = oracleHeatStore();
  final ids = {for (final task in tasks) task.id};

  test('the set of the heatmap has only one of each id', () {
    expect(ids, hasLength(tasks.length));
  });

  test('the set has the saved tasks without the removed ones', () {
    expect(store.removed, isNotEmpty);
    expect(ids.intersection(store.removed), isEmpty);
    final kept = {for (final task in store.tasks) task.id}
      ..removeAll(store.removed);
    expect(ids, containsAll(kept));
  });

  test('the store has each row of the file and no day worked out', () {
    final rows = oracleHeatRows('year').length + oracleHeat('tasks').length;

    expect(oracleHeatRows('year'), hasLength(553));
    expect(store.tasks, hasLength(rows));
    expect(tasks.length, greaterThan(rows - store.removed.length));
  });

  test('a removed day of a routine is not worked out again', () {
    final removed = store.removed.where((id) => routineDayOf(id) != null);

    expect(removed, isNotEmpty);
    expect(ids.intersection(removed.toSet()), isEmpty);
  });
}
