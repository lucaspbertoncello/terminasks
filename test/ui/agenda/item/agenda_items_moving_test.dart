import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/agenda/lane_share.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_block.dart';

import '../../../support/look/agenda_state.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_look.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/pump/agenda_items.dart';

/// The block of each state that was measured while it was held, and the hours
/// that it says, in minutes.
const Map<String, (String, DaySpan)> _held = {
  'agendaMoving': ('dinner', (start: 840, end: 900)),
  'agendaStretching': ('budget', (start: 780, end: 900)),
};

void main() {
  for (final MapEntry(key: name, value: (id, span)) in _held.entries) {
    for (final tone in Tone.values) {
      testWidgets('the block of $name is the one of today, in ${tone.code}', (
        tester,
      ) async {
        await withShadows(() async {
          final state = agendaState(name);
          final block = agendaWeekOf(state).days
              .expand((day) => day.blocks)
              .singleWhere((block) => block.task.id == id);
          final task = block.task;
          await pumpLook(
            tester,
            state.look,
            AgendaTaskBlock(
              block: (
                task: task,
                span: span,
                share: wholeDay,
                outcome: null,
                isMoving: true,
              ),
              category: categoryOfTask(state, task),
              now: state.scene.now,
              isSelected: false,
              onToggle: () {},
              onOpen: () {},
            ),
            at: state.look.parts['block:$id']!.rect,
            tone: tone,
            fills: true,
          );
          await tester.pump();

          expect(
            await lookDifferences(
              tester,
              state.look,
              tone: tone,
              covers: (path) =>
                  path == 'block:$id' || path.startsWith('block:$id/'),
            ),
            isEmpty,
          );
        });
      });
    }
  }
}
