import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';

void main() {
  test('has the parts of every routine, and follows a change', () async {
    final first = samplePart();
    final other = samplePart(id: 'p2', routineId: 'r2');
    final container = await boardContainer(
      parts: [first, other],
      categories: [waterCategory],
    );
    await boardLoaded(container);

    expect(container.read(routinePartsProvider).value, [first, other]);

    final ended = samplePart(untilDay: Day(2026, 12, 23));
    await container
        .read(routinesRepositoryProvider)
        .apply(RoutineChange(routineId: 'r1', parts: [ended]));
    await pumpEventQueue();

    expect(container.read(routinePartsProvider).value, [ended, other]);
  });
}
