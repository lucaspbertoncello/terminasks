import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_frame.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/color_slack.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

Finder _part(String key) => find.byKey(ValueKey(key));

double _width(WidgetTester tester, String part) {
  return tester.getRect(_part(part)).width;
}

/// The color of the block, away from all that is in it.
Future<Color> _ground(WidgetTester tester) async {
  return (await capturePixels(tester)).at(40 + 4, 40 + 60);
}

/// The color just left of the block, where its ring goes.
Future<Color> _ring(WidgetTester tester) async {
  return (await capturePixels(tester)).at(39, 40 + 42);
}

void main() {
  final colors = clayPalette(Tone.dark);
  final agenda = TerminalTints(colors, Tone.dark).agenda;
  Matcher ground({required bool isHovered}) {
    return isSameColorAs(
      agenda.ground(colors.violet, isHovered: isHovered, isDone: false),
      threshold: colorSlack,
    );
  }

  testWidgets('a box that is born popping goes from 1.4 to its size', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock(isPopping: true));
    expect(_width(tester, 'box'), moreOrLessEquals(13 * 1.4, epsilon: 0.01));

    await tester.pump(const Duration(milliseconds: 300));

    expect(_width(tester, 'box'), moreOrLessEquals(13, epsilon: 0.01));
  });

  testWidgets('a box pops when it is told to', (tester) async {
    await pumpAgendaItem(tester, sampleBlock());
    expect(_width(tester, 'box'), 13);

    await pumpAgendaItem(tester, sampleBlock(isPopping: true));
    await tester.pump();

    expect(_width(tester, 'box'), moreOrLessEquals(13 * 1.4, epsilon: 0.01));
    await tester.pumpAndSettle();
    expect(_width(tester, 'box'), moreOrLessEquals(13, epsilon: 0.01));
  });

  testWidgets('the inside of the box grows when the task is done', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock());
    final done = bread().copyWith(status: TaskStatus.done);

    await pumpAgendaItem(tester, sampleBlock(task: done));
    await tester.pump();
    expect(_width(tester, 'fill'), moreOrLessEquals(0, epsilon: 0.01));
    await tester.pump(const Duration(milliseconds: 90));
    expect(_width(tester, 'fill'), greaterThan(1));
    await tester.pumpAndSettle();

    expect(_width(tester, 'fill'), moreOrLessEquals(7, epsilon: 0.01));
  });

  testWidgets('the mouse grows the box', (tester) async {
    await pumpAgendaItem(tester, sampleBlock());
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(_part('box')));
    await tester.pumpAndSettle();

    expect(_width(tester, 'box'), moreOrLessEquals(13 * 1.08, epsilon: 0.01));
  });

  testWidgets('the ground changes little by little under the mouse', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock(category: house));
    expect(await _ground(tester), ground(isHovered: false));
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(_part('title')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(await _ground(tester), isNot(ground(isHovered: false)));
    expect(await _ground(tester), isNot(ground(isHovered: true)));
    await tester.pumpAndSettle();

    expect(await _ground(tester), ground(isHovered: true));
  });

  testWidgets('the selected block has a ring outside it', (tester) async {
    await pumpAgendaItem(tester, sampleBlock());
    expect(await _ring(tester), colors.bg);

    await pumpAgendaItem(tester, sampleBlock(isSelected: true));
    await tester.pumpAndSettle();

    expect(await _ring(tester), colors.accent);
    expect((await capturePixels(tester)).at(38, 40 + 42), colors.bg);
  });

  testWidgets('with motion reduced, all is in its place at once', (
    tester,
  ) async {
    await pumpAgendaItem(
      tester,
      sampleBlock(isPopping: true),
      isMotionReduced: true,
    );

    expect(_width(tester, 'box'), moreOrLessEquals(13, epsilon: 0.01));
  });

  testWidgets('the block that moves casts a shadow below it', (tester) async {
    await withShadows(() async {
      await pumpAgendaItem(tester, sampleBlock(isMoving: true));

      final photo = await capturePixels(tester);

      expect(photo.at(40 + 150, 40 + 85 + 10), isNot(colors.bg));
    });
  });

  testWidgets('the block that moves has the ring without being selected', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock(isMoving: true));
    await tester.pumpAndSettle();

    expect(await _ring(tester), colors.accent);
    expect((await capturePixels(tester)).at(38, 40 + 42), isNot(colors.accent));
  });

  testWidgets('the shadow of the block that moves is the one of today', (
    tester,
  ) async {
    await pumpAgendaItem(tester, sampleBlock(isMoving: true));

    final grounds = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(AgendaItemFrame),
        matching: find.byType(DecoratedBox),
      ),
    );
    final shadows = [
      for (final ground in grounds)
        ...?(ground.decoration as BoxDecoration).boxShadow,
    ];

    expect(shadows, [
      browserShadow(color: colors.shadow, down: 16, blur: 32, spread: -14),
    ]);
  });
}
