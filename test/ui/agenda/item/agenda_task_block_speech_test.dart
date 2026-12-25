import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/input/show_tooltip.dart';
import '../../../support/oracle/measured_moment.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

Finder _part(String key) => find.byKey(ValueKey(key));

void main() {
  testWidgets('the tooltip says the task and its hours', (tester) async {
    await pumpAgendaItem(tester, sampleBlock());

    await showTooltip(tester, tester.getCenter(_part('title')));

    expect(find.text('Comprar pão · 14:00–15:00'), findsOneWidget);
  });

  testWidgets('the screen reader hears the card of the task and the box', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(category: house, calls: calls));
    final label = taskLabel(bread(), now: measuredMoment, category: house);
    final block = find.semantics.byLabel(label);

    expect(block, findsOne);
    expect(find.semantics.byLabel('Concluir: Comprar pão'), findsOne);
    tester.semantics.tap(block);
    expect(calls, ['open']);
  });

  testWidgets('the box of a done task offers to open it again', (tester) async {
    final done = bread().copyWith(status: TaskStatus.done);
    await pumpAgendaItem(tester, sampleBlock(task: done));

    expect(find.semantics.byLabel('Reabrir: Comprar pão'), findsOne);
  });
}
