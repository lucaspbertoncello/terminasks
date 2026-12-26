import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/ui/board/routines/routine_parts_arrival_provider.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';

import '../../../support/routines/sample_part.dart';

void main() {
  test('says when the parts come and when they fail, and nothing of one that '
      'changes', () async {
    final parts = StreamController<List<RoutinePart>>();
    addTearDown(parts.close);
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [routinePartsProvider.overrideWith((ref) => parts.stream)],
    );
    final told = <AsyncValue<void>>[];
    final arrival = container.listen(
      routinePartsArrivalProvider,
      (_, arrival) => told.add(arrival),
    );
    expect(arrival.read(), isA<AsyncLoading<void>>());

    parts.add([samplePart()]);
    await pumpEventQueue();
    expect(told.single, isA<AsyncData<void>>());

    parts.add([samplePart(untilDay: Day(2026, 12, 23))]);
    await pumpEventQueue();
    expect(told, hasLength(1));

    parts.addError(Exception('locked'));
    await pumpEventQueue();
    expect(told.last, isA<AsyncError<void>>());
  });
}
