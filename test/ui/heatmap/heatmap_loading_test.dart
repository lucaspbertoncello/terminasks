import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';

import '../../support/database/heatmap_container.dart';
import '../../support/tasks/sample_task.dart';

/// The three readings that the map waits for, told by the test.
final class _Readings {
  _Readings() {
    addTearDown(tasks.close);
    addTearDown(categories.close);
    addTearDown(parts.close);
  }

  // The week of the open day is read too.
  final StreamController<List<Task>> tasks = StreamController.broadcast();
  final StreamController<List<Category>> categories = StreamController();
  final StreamController<List<RoutinePart>> parts = StreamController();

  late final Map<String, StreamController<Object?>> _all = {
    'tasks': tasks,
    'categories': categories,
    'parts': parts,
  };

  /// Brings the one called [name].
  void bring(String name) {
    switch (name) {
      case 'tasks':
        tasks.add([sampleTask()]);
      case 'categories':
        categories.add(const []);
      default:
        parts.add(const []);
    }
  }

  /// Breaks the one called [name].
  void fail(String name) => _all[name]?.addError(StateError('broken'));
}

void main() {
  late _Readings readings;
  late AsyncValue<Heatmap> Function() heatmap;

  setUp(() async {
    readings = _Readings();
    final container = await heatmapContainer(
      tasksRead: () => readings.tasks.stream,
      overrides: [
        categoriesProvider.overrideWith((ref) => readings.categories.stream),
        routinePartsProvider.overrideWith((ref) => readings.parts.stream),
      ],
    );
    heatmap = container.watchHeatmap();
    await pumpEventQueue();
  });

  const names = ['tasks', 'categories', 'parts'];

  for (final last in names) {
    test('the map is loading until the $last come', () async {
      names.where((name) => name != last).forEach(readings.bring);
      await pumpEventQueue();
      expect(heatmap(), isA<AsyncLoading<Heatmap>>());

      readings.bring(last);
      await pumpEventQueue();

      expect(heatmap().requireValue.stats.first.note, 'de 1');
    });

    test('a failure in the $last is worth more than what was read, and goes '
        'with the next list', () async {
      names.forEach(readings.bring);
      await pumpEventQueue();
      expect(heatmap(), isA<AsyncData<Heatmap>>());

      readings.fail(last);
      await pumpEventQueue();
      expect(heatmap(), isA<AsyncError<Heatmap>>());

      readings.bring(last);
      await pumpEventQueue();
      expect(heatmap(), isA<AsyncData<Heatmap>>());
    });
  }
}
