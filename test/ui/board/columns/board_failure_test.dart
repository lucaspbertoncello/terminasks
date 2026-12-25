import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/tasks/day_marks_provider.dart';
import 'package:terminasks/ui/board/tasks/day_progress_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/fakes/watched_tasks_repository.dart';
import '../../../support/tasks/sample_task.dart';

/// Expects the board to have failed, with no mark and no progress.
void _expectFailed(ProviderContainer container) {
  final board = container.read(boardProvider);
  expect(board, isA<AsyncError<BoardView>>());
  expect(board.value, isNull);
  expect(container.read(dayMarksProvider), isEmpty);
  expect(container.read(dayProgressProvider).total, 0);
}

/// Expects the board, the marks and the progress to have one task, to do today.
void _expectOneTask(ProviderContainer container) {
  expect(container.read(boardProvider).value?.dayCount, 1);
  expect(container.read(dayMarksProvider), {
    Day(2026, 12, 24): (openCount: 1, lateCount: 0),
  });
  expect(container.read(dayProgressProvider).total, 1);
}

void main() {
  group('when the reading fails', () {
    test('at once, it is an error', () async {
      final container = await boardContainer(
        overrides: [
          watchedTasksRepository(answer: () => throw Exception('locked')),
        ],
      );
      await boardLoaded(container);

      _expectFailed(container);
    });

    test('after a list, it is an error until the next one', () async {
      final week = StreamController<List<Task>>();
      addTearDown(week.close);
      final container = await boardContainer(
        overrides: [watchedTasksRepository(answer: () => week.stream)],
      );
      week.add([sampleTask()]);
      await boardLoaded(container);
      _expectOneTask(container);

      week.addError(Exception('locked'));
      await pumpEventQueue();
      _expectFailed(container);

      // The same tasks as before: they are news after a failure.
      week.add([sampleTask()]);
      await pumpEventQueue();
      _expectOneTask(container);
    });

    test('for the categories, it is an error too', () async {
      final container = await boardContainer(
        overrides: [
          categoriesProvider.overrideWith(
            (ref) => Stream.error(Exception('locked')),
          ),
        ],
      );
      await boardLoaded(container);

      expect(container.read(boardProvider), isA<AsyncError<BoardView>>());
    });
  });
}
