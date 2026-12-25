import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_box.dart';

import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

const Size _size = Size(300, 85);

/// Presses the mouse at [from], in the item, and lets it go [by] away.
Future<void> _slip(WidgetTester tester, Offset from, Offset by) async {
  final mouse = await tester.startGesture(
    itemCorner + from,
    kind: PointerDeviceKind.mouse,
  );
  await mouse.moveBy(by);
  await mouse.up();
  await tester.pump();
}

void main() {
  final done = bread().copyWith(status: TaskStatus.done);
  final items = <(String, Widget Function(List<String>), List<String>)>[
    (
      'a plate of the hours',
      (calls) => samplePlate(span: (start: 840, end: 900), calls: calls),
      [],
    ),
    ('a done block', (calls) => sampleBlock(task: done, calls: calls), []),
    ('an open block', (calls) => sampleBlock(calls: calls), ['grab']),
  ];

  for (final (name, item, onPress) in items) {
    testWidgets('a click that slips 30 px inside $name opens it', (
      tester,
    ) async {
      final calls = <String>[];
      await pumpAgendaItem(tester, item(calls), size: _size);

      await _slip(tester, const Offset(200, 40), const Offset(-30, 0));

      expect(calls, [...onPress, 'open']);
    });

    testWidgets('a click that slips out of $name opens nothing', (
      tester,
    ) async {
      final calls = <String>[];
      await pumpAgendaItem(tester, item(calls), size: _size);

      await _slip(tester, const Offset(290, 40), const Offset(30, 0));

      expect(calls, onPress);
    });
  }

  // The box and the block behind it both want the click.
  testWidgets('a click that slips 28 px inside the box of a block completes '
      'the task', (tester) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(calls: calls), size: _size);
    final area = tester.getRect(find.byType(AgendaTaskBox));

    await _slip(
      tester,
      area.topLeft - itemCorner + const Offset(3, 3),
      const Offset(20, 20),
    );

    expect(calls, ['toggle']);
  });

  testWidgets('a press on the grip that slips into the block opens nothing', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpAgendaItem(tester, sampleBlock(calls: calls), size: _size);

    await _slip(tester, const Offset(200, 82), const Offset(0, -30));

    expect(calls, ['stretch']);
  });
}
