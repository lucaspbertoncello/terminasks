import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/color_slack.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

void main() {
  final colors = clayPalette(Tone.dark);
  final agenda = TerminalTints(colors, Tone.dark).agenda;

  testWidgets('the ground of the tag of an extreme ends on a whole pixel', (
    tester,
  ) async {
    final urgent = bread().copyWith(priority: TaskPriority.extreme);
    await pumpAgendaItem(
      tester,
      sampleChip(task: urgent),
      size: const Size(300, 28),
    );

    final photo = await capturePixels(tester);

    // The tag starts 30 px into the chip and its letters ask for 72.4 px.
    expect(photo.at(40 + 30 + 71, 40 + 14), colors.hot);
    expect(
      photo.at(40 + 30 + 72, 40 + 14),
      isSameColorAs(
        agenda.ground(colors.fg3, isHovered: false, isDone: false),
        threshold: colorSlack,
      ),
    );
  });

  testWidgets('the line of the grip is on whole pixels in a block of odd '
      'width', (tester) async {
    await pumpAgendaItem(
      tester,
      sampleBlock(isMoving: true),
      size: const Size(299, 85),
    );

    final photo = await capturePixels(tester);

    // (299 - 16) / 2 is 141.5: the line goes from 142 to 158, with round
    // corners in the first and in the last column.
    const row = 40 + 85 - 3;
    final ground = isSameColorAs(
      agenda.movingGround(colors.fg3),
      threshold: colorSlack,
    );
    expect(photo.at(40 + 141, row), ground);
    expect(photo.at(40 + 143, row), colors.fg3);
    expect(photo.at(40 + 156, row), colors.fg3);
    expect(photo.at(40 + 158, row), ground);
  });

  testWidgets('the grip shows with the mouse on a block of odd width', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock(), size: const Size(299, 85));
    final mouse = await addMouse(tester);

    await mouse.moveTo(const Offset(100, 60));
    await tester.pumpAndSettle();

    final photo = await capturePixels(tester);
    expect(photo.at(40 + 143, 40 + 85 - 3), colors.fg3);
  });

  // In physical pixels: where the box starts, from the corner of the screen,
  // how wide it is and how thick its border.
  const boxes = [
    (1.25, 61, 59, 16, 1),
    (1.5, 74, 71, 20, 2),
    (1.75, 86, 83, 23, 2),
  ];
  for (final (scale, left, top, side, border) in boxes) {
    for (final (name, item, height) in [
      ('a block', sampleBlock(category: house), 84.0),
      ('a chip', sampleChip(category: house), 28.0),
    ]) {
      testWidgets('the border of the box of $name is on whole pixels at '
          '$scale', (tester) async {
        await pumpAgendaItem(
          tester,
          item,
          size: Size(300, height),
          pixelRatio: scale,
        );
        final ground = agenda.ground(
          colors.violet,
          isHovered: false,
          isDone: false,
        );
        final ink = agenda.boxBorder(colors.violet, isDone: false);
        final line = ['ground', ...List.filled(border, 'border'), 'ground'];
        // A border that is spread over one more pixel is dozens of levels off.
        String named(Color color) {
          if (isCloseColor(color, ground, 3)) {
            return 'ground';
          }
          return isCloseColor(color, ink, 3) ? 'border' : colorCode(color);
        }

        final photo = await capturePixels(tester);

        List<String> across(int from, Color Function(int at) read) {
          return [for (var i = -1; i <= border; i++) named(read(from + i))];
        }

        final row = top + side ~/ 2;
        final column = left + side ~/ 2;
        expect(across(left, (x) => photo.at(x, row)), line);
        expect(across(left + side - border, (x) => photo.at(x, row)), line);
        expect(across(top, (y) => photo.at(column, y)), line);
        expect(across(top + side - border, (y) => photo.at(column, y)), line);
      });
    }
  }

  for (final (scale, thickness) in [(1.25, 1), (1.75, 2)]) {
    testWidgets('the line across the title of a done chip fills whole rows at '
        '$scale', (tester) async {
      // Dots stand low: above them, only the line is over the ground.
      final done = bread().copyWith(
        title: '..........',
        status: TaskStatus.done,
      );
      await pumpAgendaItem(
        tester,
        sampleChip(task: done),
        size: const Size(300, 28),
        pixelRatio: scale,
      );
      final title = tester.getRect(find.byKey(const ValueKey('title')));

      final photo = await capturePixels(tester);

      final x = (title.left * scale).round() + 4;
      final top = (title.top * scale).round();
      final ground = photo.at(x, top);
      final struck = [
        for (var y = top; y < top + (14 * scale).floor(); y++)
          if (photo.at(x, y) != ground) photo.at(x, y),
      ];
      expect(
        struck,
        List.filled(
          thickness,
          isSameColorAs(
            Color.alphaBlend(agenda.struckLine, ground),
            threshold: colorSlack,
          ),
        ),
      );
    });
  }

  testWidgets('a block that is narrower than the line of the grip is drawn', (
    tester,
  ) async {
    final burning = bread().copyWith(
      priority: TaskPriority.extreme,
      endTime: ClockTime(16, 0),
    );
    for (final width in [15.0, 14.0, 12.0, 7.0]) {
      await pumpAgendaItem(
        tester,
        sampleBlock(task: burning, isMoving: true),
        size: Size(width, 85),
      );

      expect(tester.takeException(), isNull, reason: '$width px');
    }
  });
}
