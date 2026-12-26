import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/agenda/agenda_pane.dart';
import 'package:terminasks/ui/agenda/grid/now_line.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_block.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_box_face.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../support/clock/running_clock.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

const Duration _second = Duration(seconds: 1);

/// The block of the task [id] as it was last drawn.
AgendaTaskBlock _drawn(WidgetTester tester, String id) {
  return tester.widget(
    find.ancestor(of: agendaBlock(id), matching: find.byType(AgendaTaskBlock)),
  );
}

bool _isOverdue(WidgetTester tester, String id) {
  return tester
      .widget<AgendaTaskBoxFace>(
        find.descendant(
          of: agendaBlock(id),
          matching: find.byType(AgendaTaskBoxFace),
        ),
      )
      .isOverdue;
}

double _lineTop(WidgetTester tester) {
  return tester.widget<NowLine>(find.byType(NowLine)).top;
}

void main() {
  testWidgets('each second draws only the blocks with a lit fuse', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        timedTask(
          'lit',
          start: 14,
          end: 16,
        ).copyWith(priority: TaskPriority.extreme),
        timedTask('common', start: 14, end: 16),
        timedTask(
          'burnt',
          start: 9,
          end: 10,
        ).copyWith(priority: TaskPriority.extreme),
      ],
      readNow: runningClock(tester),
    );
    final common = _drawn(tester, 'common');
    final burnt = _drawn(tester, 'burnt');
    final pane = tester.widget(find.byType(AgendaPane));

    for (var second = 1; second <= 3; second++) {
      await tester.pump(_second);
      expect(_drawn(tester, 'lit').now.second, second);
    }

    expect(_drawn(tester, 'common'), same(common));
    expect(_drawn(tester, 'burnt'), same(burnt));
    expect(tester.widget(find.byType(AgendaPane)), same(pane));
  });

  testWidgets('each minute the line goes on and the ones that are due turn '
      'red, also under the form', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        sampleTask().copyWith(
          startTime: () => ClockTime(14, 0),
          endTime: ClockTime(14, 50),
        ),
      ],
      readNow: runningClock(tester),
    );
    expect(_isOverdue(tester, 't1'), isFalse);
    final before = _lineTop(tester);

    layersOf(tester).open(const TaskFormLayer(NewTaskTarget()));
    await settleLayer(tester);
    await tester.pump(const Duration(minutes: 15));

    expect(formBox, findsOneWidget);
    // 44 px an hour.
    expect(_lineTop(tester), before + 11);
    expect(_isOverdue(tester, 't1'), isTrue);
  });
}
