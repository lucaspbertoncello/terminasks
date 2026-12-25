import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

Finder _part(String key) => find.byKey(ValueKey(key));

/// Where [part] is inside its block.
Rect _inBlock(WidgetTester tester, String part) {
  return tester.getRect(_part(part)).shift(-itemCorner);
}

Task _urgent() => bread().copyWith(priority: TaskPriority.extreme);

void main() {
  testWidgets('the box and the title start below the top of the block', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock());

    expect(_inBlock(tester, 'box'), const Rect.fromLTWH(9, 8, 13, 13));
    final title = _inBlock(tester, 'title');
    expect((title.left, title.top, title.width), (30, 5, 261));
  });

  testWidgets('a short block has one line in the middle of its height', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock(), size: const Size(300, 19));

    expect(_inBlock(tester, 'box').top, 3);
    final title = _inBlock(tester, 'title');
    expect((title.top, title.height), (1, 18));
  });

  testWidgets('the title has as many lines as the block takes', (tester) async {
    final long = bread().copyWith(title: List.filled(30, 'pão').join(' '));
    await pumpAgendaItem(
      tester,
      sampleBlock(task: long),
      size: const Size(120, 85),
    );

    expect(_inBlock(tester, 'title').height, 4 * 18);
  });

  testWidgets('a block of 122 px has no box, and one of 123 has it', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock(), size: const Size(122, 41));
    expect(_part('box'), findsNothing);
    expect(_inBlock(tester, 'title').left, 9);

    await pumpAgendaItem(tester, sampleBlock(), size: const Size(123, 41));
    expect(_part('box'), findsOneWidget);
  });

  testWidgets('a narrow block keeps only the mark of an extreme', (
    tester,
  ) async {
    await pumpAgendaItem(
      tester,
      sampleBlock(task: _urgent()),
      size: const Size(218, 41),
    );
    expect(find.text('!'), findsOneWidget);

    await pumpAgendaItem(
      tester,
      sampleBlock(task: _urgent()),
      size: const Size(219, 41),
    );
    expect(find.text('!extreme'), findsOneWidget);
  });

  testWidgets('the fuse runs along the foot, away from the corners', (
    tester,
  ) async {
    final burning = _urgent().copyWith(endTime: ClockTime(16, 0));
    await pumpAgendaItem(tester, sampleBlock(task: burning));

    final fuse = _inBlock(tester, 'fuse');
    expect((fuse.left, fuse.top, fuse.height), (7, 83, 2));
    expect(fuse.right, lessThanOrEqualTo(293));
  });

  testWidgets('only a block that moves says its hours', (tester) async {
    await pumpAgendaItem(tester, sampleBlock());
    expect(_part('time'), findsNothing);

    await pumpAgendaItem(tester, sampleBlock(isMoving: true));

    expect(find.text('14:00–15:00'), findsOneWidget);
    final time = _inBlock(tester, 'time');
    expect((time.right, time.bottom, time.height), (294, 81, 18));
  });

  testWidgets('the line of the grip shows with the mouse', (tester) async {
    await pumpAgendaItem(tester, sampleBlock());
    final line = clayPalette(Tone.dark).fg3;
    Future<Color> middle() async {
      final photo = await capturePixels(tester);
      return photo.at(40 + 150, 40 + 85 - 3);
    }

    final rest = await middle();
    expect(rest, isNot(line));
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(_part('title')));
    await tester.pumpAndSettle();

    expect(await middle(), line);
  });

  testWidgets('a block that moves shows the grip without the mouse', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock(isMoving: true));
    final colors = clayPalette(Tone.dark);

    final photo = await capturePixels(tester);

    expect(photo.at(40 + 150, 40 + 85 - 3), colors.fg3);
  });

  testWidgets('a word that does not fit has a line of its own, and is cut at '
      'the edge', (tester) async {
    final narrow = bread().copyWith(title: 'Bloco estreito');
    // 50 px of text: 'estreito' asks for more, and there are four lines.
    await pumpAgendaItem(
      tester,
      sampleBlock(task: narrow),
      size: const Size(68, 85),
    );
    final title = tester.getRect(_part('title'));

    final photo = await capturePixels(tester);

    final ground = photo.at(40 + 4, 40 + 70);
    bool isWritten(int line) {
      final top = title.top.round() + 18 * line;
      return [
        for (var x = title.left.round(); x < title.right.round(); x++)
          for (var y = top; y < top + 18; y++) photo.at(x, y),
      ].any((color) => color != ground);
    }

    expect([isWritten(0), isWritten(1), isWritten(2)], [true, true, false]);
  });

  testWidgets('nothing is painted outside the block', (tester) async {
    final long = _urgent().copyWith(
      title: List.filled(6, 'palavracomprida').join(' '),
    );
    await pumpAgendaItem(
      tester,
      sampleBlock(task: long),
      size: const Size(60, 41),
    );
    final ground = clayPalette(Tone.dark).bg;
    const block = Rect.fromLTWH(40, 40, 60, 41);

    final photo = await capturePixels(tester);

    final outside = [
      for (var x = 0; x < 160; x++)
        for (var y = 0; y < 130; y++)
          if (!block.contains(Offset(x + 0.5, y + 0.5)) &&
              photo.at(x, y) != ground)
            (x, y),
    ];
    expect(outside, isEmpty);
  });
}
