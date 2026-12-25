import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';
import 'package:terminasks/ui/agenda/item/agenda_item.dart';
import 'package:terminasks/ui/agenda/item/agenda_plate.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_block.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_chip.dart';

import '../../../support/oracle/measured_moment.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

AgendaSpot _hours(AgendaOutcome? outcome) {
  final task = bread();
  return HoursSpot((
    task: task,
    span: spanOf(task),
    share: wholeDay,
    outcome: outcome,
    isMoving: false,
  ));
}

AgendaSpot _strip(AgendaOutcome? outcome, {bool isLate = false}) {
  return StripSpot((task: bread(), outcome: outcome), isLate: isLate);
}

Future<T> _pump<T extends Widget>(WidgetTester tester, AgendaSpot spot) async {
  await pumpAgendaItem(
    tester,
    AgendaItem(
      spot: spot,
      category: null,
      now: measuredMoment,
      isSelected: false,
      onToggle: () {},
      onOpen: () {},
    ),
  );
  return tester.widget<T>(find.byType(T));
}

void main() {
  testWidgets('with nothing to tell, it is a block in the hours and a chip in '
      'a strip', (tester) async {
    expect(
      (await _pump<AgendaTaskBlock>(tester, _hours(null))).block.task.id,
      't1',
    );

    for (final isLate in [false, true]) {
      final spot = _strip(null, isLate: isLate);
      expect((await _pump<AgendaTaskChip>(tester, spot)).isLate, isLate);
    }
  });

  testWidgets('once it is told what became of it, it is a plate in both', (
    tester,
  ) async {
    final hours = _hours(AgendaOutcome.skipped);
    final plate = await _pump<AgendaPlate>(tester, hours);
    expect(plate.outcome, AgendaOutcome.skipped);
    expect(plate.span, spanOf(bread()));

    final strip = _strip(AgendaOutcome.done);
    expect((await _pump<AgendaPlate>(tester, strip)).span, isNull);
  });
}
