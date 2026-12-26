import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/shared/scroll/scroll_to_show.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/cursor/places_of.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _whole = Duration(seconds: 1);

void main() {
  testWidgets('a card that slides from another column is seen only inside its '
      'own, as in today\'s app', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 1),
    );
    // A late column takes the place of the one of the card.
    await changeBoard(
      tester,
      container,
      (tasks) =>
          tasks.add(sampleTask(id: 'late').copyWith(status: TaskStatus.late)),
    );
    await tester.pump(const Duration(milliseconds: 32));
    final list = placesOf(tester).slotOf(placeOfList(TaskStatus.todo))!;
    final card = shownOf(tester, 'task0');
    expect(card.left, lessThan(list.left - 60));
    expect(card.right, greaterThan(list.left + 60));

    final photo = await capturePixels(tester);

    // Under what is on the card, inside of its border.
    final y = card.bottom.round() - 6;
    final colors = clayPalette(Tone.dark);
    expect(photo.at(list.left.round() - 40, y), colors.bg);
    expect(photo.at(list.left.round() + 40, y), colors.bg2);
  });

  testWidgets('a card on its way is brought into sight where it is going to', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 30),
    );
    await changeBoard(
      tester,
      container,
      (tasks) => tasks.add(
        sampleTask(id: 'new').copyWith(status: TaskStatus.doing, position: -1),
      ),
    );
    final list = placesOf(tester).slotOf(placeOfList(TaskStatus.doing))!;
    expect(
      shownOf(tester, 'task20').top,
      lessThan(slotOf(tester, 'task20').top),
    );

    unawaited(
      scrollToShow(
        tester.element(find.byKey(const ValueKey('card:task20'))),
        duration: const Duration(milliseconds: 200),
      ),
    );
    await tester.pump();
    await tester.pump(_whole);

    expect(tester.getRect(cardPart('task20')).bottom, list.bottom);
  });
}
