import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/today_look.dart';
import '../../../support/look/written_text.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/ink_columns.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/sample_task.dart';

const double _narrow = 211;

final _colors = clayPalette(Tone.dark);

void main() {
  for (final (description, height) in [
    ('', 87.0),
    ('Só as da varanda.', 111.0),
  ]) {
    testWidgets('a card is $height px high with "$description" as its '
        'description', (tester) async {
      final task = sampleTask().copyWith(
        description: description,
        status: TaskStatus.done,
      );
      await pumpCards(tester, [testCard(task)]);

      expect(tester.getSize(cardPart('t1')).height, height);
      expect(
        cardPart('t1', 'description'),
        description.isEmpty ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('a card that is given nowhere to go has no button', (
    tester,
  ) async {
    await pumpCards(tester, [testCard(sampleTask(), onMoveOn: null)]);

    expect(cardPart('t1', 'box'), findsOneWidget);
    expect(cardPart('t1', 'move'), findsNothing);
  });

  testWidgets('a title of 90 letters with no space breaks inside the card', (
    tester,
  ) async {
    await pumpCards(tester, [
      testCard(sampleTask().copyWith(title: 'm' * 90)),
    ], width: _narrow);

    // 146 px, with 15 letters of 9.6 px in each line.
    final title = tester.getRect(cardPart('t1', 'title'));
    expect(title, const Rect.fromLTWH(50, 14, 146, 6 * 24));
    final [ink] = inkColumns(await capturePixels(tester), [
      Rect.fromLTRB(title.left, title.top, _narrow - 1, title.bottom),
    ], ground: _colors.bg2);
    expect(ink!.last, lessThan(146));
  });

  testWidgets('a category of 24 letters takes one line of a narrow card, and '
      'ends in an ellipsis', (tester) async {
    final category = Category(
      id: 'c1',
      name: 'Associação dos moradores',
      color: CategoryColor.blue,
    );
    await pumpCards(tester, [
      testCard(sampleTask(), category: category, isNarrow: true),
    ], width: _narrow);

    final tag = tester.getRect(cardPart('t1', 'category'));
    final move = tester.getRect(cardPart('t1', 'move'));
    expect(tag.height, 20);
    expect(tag.left, 50);
    expect(tag.right, lessThanOrEqualTo(move.left - 10));
    _expectEllipsis(tester, 'category');
  });

  testWidgets('a long description takes one line, and ends in an ellipsis', (
    tester,
  ) async {
    final task = sampleTask().copyWith(
      description: 'Só as da varanda, antes de o sol bater nelas.',
    );
    await pumpCards(tester, [testCard(task, isNarrow: true)], width: _narrow);

    expect(tester.getSize(cardPart('t1', 'description')).height, 20);
    _expectEllipsis(tester, 'description');
  });

  testWidgets('a description shows on one line what comes after its line '
      'breaks', (tester) async {
    await pumpCards(tester, [
      testCard(sampleTask().copyWith(description: 'uma\r\n\r\nduas   três')),
    ]);

    final description = cardPart('t1', 'description');
    expect(tester.getSize(description).height, 20);
    final runs = writtenRuns(tester.element(description));
    expect(runs.map((run) => run.text).join(), '// uma duas três');
  });

  testWidgets('the due line goes over the border of a narrow card and past it, '
      'and is cut inside the border of an extreme one', (tester) async {
    final task = sampleTask().copyWith(
      status: TaskStatus.late,
      dueDay: Day(2026, 1, 20),
      lateFromDay: () => Day(2026, 1, 20),
    );
    await pumpCards(tester, [testCard(task, isNarrow: true)], width: _narrow);
    final due = tester.getRect(cardPart('t1', 'due'));
    expect(due.right, greaterThan(_narrow));
    expect(due.height, 20);
    Future<List<List<Color>>> columnsFrom(int left, int right) async {
      final photo = await capturePixels(tester);
      return [
        for (var x = left; x < right; x++)
          photo.column(x).sublist(due.top.round(), due.bottom.round()),
      ];
    }

    final past = await columnsFrom(211, due.right.floor());
    expect(past.expand((column) => column).toSet().length, greaterThan(1));

    final extreme = task.copyWith(priority: TaskPriority.extreme);
    await pumpCards(tester, [
      testCard(extreme, isNarrow: true),
    ], width: _narrow);
    expect(tester.getRect(cardPart('t1', 'due')), due);
    // The letters go on until the border, which stays whole.
    final inside = await columnsFrom(200, 210);
    expect(inside.expand((column) => column).toSet().length, greaterThan(1));
    final [border, outside] = await columnsFrom(210, 212);
    expect(border.toSet(), {_colors.line});
    expect(outside.toSet(), {_colors.bg});
  });

  testWidgets('the height of a card is known without drawing it', (
    tester,
  ) async {
    final look = TodayLook.read('boardSmallest');
    final ids = [
      for (final path in look.parts.keys)
        if (path.startsWith('card:') && !path.contains('/'))
          path.substring('card:'.length),
    ];
    expect(ids, hasLength(8));

    for (final id in ids) {
      await pumpCards(tester, [
        measuredCard(id, isNarrow: true),
      ], width: _narrow);

      final box = tester.renderObject<RenderBox>(cardPart(id));
      expect(box.getMaxIntrinsicHeight(_narrow), box.size.height, reason: id);
      expect(box.size.height, look.parts['card:$id']!.rect.height, reason: id);
    }
  });

  for (final pixelRatio in [1.25, 1.5]) {
    testWidgets('its boxes fall on whole pixels at $pixelRatio', (
      tester,
    ) async {
      await pumpCards(
        tester,
        [measuredCard('essay')],
        width: 432,
        pixelRatio: pixelRatio,
      );

      expectWholePixels([
        tester.getRect(cardPart('essay')),
        for (final part in ['box', 'priority', 'move', 'fuse', 'spark'])
          tester.getRect(cardPart('essay', part)),
      ], pixelRatio);
    });
  }
}

/// Checks that the text of [part] does not fit, and ends in an ellipsis.
void _expectEllipsis(WidgetTester tester, String part) {
  final text = tester.renderObject<RenderParagraph>(
    find.descendant(of: cardPart('t1', part), matching: find.byType(RichText)),
  );
  expect(text.didExceedMaxLines, isTrue);
  expect(text.overflow, TextOverflow.ellipsis);
}
