import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/fakes/answered_routines_repository.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  late StreamController<List<RoutinePart>> parts;
  late ProviderContainer container;

  setUp(() async {
    parts = StreamController();
    addTearDown(parts.close);
    container = await boardContainer(
      tasks: [sampleTask()],
      overrides: [answeredRoutinesRepository(watched: () => parts.stream)],
    );
    await pumpEventQueue();
  });

  test('the board is loading until the parts of the routines come', () async {
    expect(container.read(dayTasksProvider).hasValue, isTrue);
    expect(container.read(categoriesProvider).hasValue, isTrue);
    expect(container.read(boardProvider), isA<AsyncLoading<BoardView>>());

    parts.add([]);
    await boardLoaded(container);

    expect(container.read(boardProvider).value?.dayCount, 1);
  });

  test('the board fails with the parts, before and after they came', () async {
    parts.addError(Exception('locked'));
    await boardLoaded(container);
    expect(container.read(boardProvider), isA<AsyncError<BoardView>>());
    expect(container.read(boardProvider).value, isNull);

    parts.add([samplePart()]);
    await pumpEventQueue();
    expect(container.read(boardProvider).value?.dayCount, 1);

    parts.addError(Exception('locked'));
    await pumpEventQueue();
    expect(container.read(boardProvider), isA<AsyncError<BoardView>>());
  });

  test('a part that changes does not make the board again', () async {
    parts.add([samplePart()]);
    await boardLoaded(container);
    final told = <Object?>[];
    container.listen(boardProvider, (_, board) => told.add(board));

    final ended = samplePart(untilDay: Day(2026, 12, 23));
    parts.add([ended]);
    await pumpEventQueue();

    expect(container.read(routinePartsProvider).value, [ended]);
    expect(told, isEmpty);
  });
}
