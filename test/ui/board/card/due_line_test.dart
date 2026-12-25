import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/written_pieces.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/standing_tasks.dart';

final _colors = clayPalette(Tone.dark);

void main() {
  final extreme = openTask.copyWith(priority: TaskPriority.extreme);
  for (final (name, task, pieces) in [
    (
      'an open task',
      openTask,
      [
        ('16:00–17:00 ', _colors.fg2, FontWeight.w400),
        ('em 1h24', _colors.fg3, FontWeight.w400),
      ],
    ),
    (
      'a task that is over',
      overTask,
      [
        ('09:00–10:00 ', _colors.red, FontWeight.w400),
        ('venceu', _colors.red, FontWeight.w400),
      ],
    ),
    (
      'a late task',
      lateTask,
      [
        ('22/12 17:00 ', _colors.red, FontWeight.w400),
        ('há 2 dias', _colors.red, FontWeight.w600),
      ],
    ),
    ('a skipped task', skippedTask, [('pulada', _colors.fg3, FontWeight.w400)]),
    ('a done task', doneTask, [('16:00–17:00', _colors.fg3, FontWeight.w400)]),
    (
      'an extreme',
      extreme,
      [
        ('16:00–17:00 ', _colors.fg2, FontWeight.w400),
        ('T−02:24:00', _colors.fg, FontWeight.w600),
      ],
    ),
    (
      'an extreme that is over',
      overTask.copyWith(priority: TaskPriority.extreme),
      [
        ('09:00–10:00 ', _colors.red, FontWeight.w400),
        ('T+04:36:00', _colors.red, FontWeight.w600),
      ],
    ),
    (
      'an extreme of another day',
      extreme.copyWith(day: Day(2026, 12, 26), dueDay: Day(2026, 12, 26)),
      [('16:00–17:00', _colors.fg2, FontWeight.w400)],
    ),
  ]) {
    testWidgets('the due line of $name has its colors', (tester) async {
      await pumpCards(tester, [testCard(task)]);

      expect(writtenPieces(tester, cardPart('t1', 'due')), pieces);
    });
  }
}
