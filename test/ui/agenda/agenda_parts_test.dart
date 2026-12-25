import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';

import '../../support/database/board_container.dart';
import '../../support/fakes/answered_routines_repository.dart';
import '../../support/routines/sample_part.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  late StreamController<List<RoutinePart>> parts;
  late ProviderContainer container;
  late List<AsyncValue<AgendaWeek>> told;

  setUp(() async {
    parts = StreamController();
    addTearDown(parts.close);
    container = await boardContainer(
      tasks: [sampleTask()],
      overrides: [answeredRoutinesRepository(watched: () => parts.stream)],
    );
    told = [];
    container.listen(agendaProvider, (_, agenda) => told.add(agenda));
    await pumpEventQueue();
  });

  test('the agenda is loading until the parts of the routines come', () async {
    expect(container.read(agendaProvider), isA<AsyncLoading<AgendaWeek>>());

    parts.add([]);
    await pumpEventQueue();

    expect(container.read(agendaProvider).value?.has('t1'), isTrue);
  });

  test('the agenda fails with the parts, before and after they came', () async {
    parts.addError(Exception('locked'));
    await pumpEventQueue();
    expect(container.read(agendaProvider), isA<AsyncError<AgendaWeek>>());

    parts.add([samplePart()]);
    await pumpEventQueue();
    expect(container.read(agendaProvider).value?.has('t1'), isTrue);

    parts.addError(Exception('locked'));
    await pumpEventQueue();
    expect(container.read(agendaProvider), isA<AsyncError<AgendaWeek>>());
  });

  test('a part that changes does not make the agenda again', () async {
    parts.add([samplePart()]);
    await pumpEventQueue();
    told.clear();

    final ended = samplePart(untilDay: Day(2026, 12, 23));
    parts.add([ended]);
    await pumpEventQueue();

    expect(container.read(routinePartsProvider).value, [ended]);
    expect(told, isEmpty);
  });
}
