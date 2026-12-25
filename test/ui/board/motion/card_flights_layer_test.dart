import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/flight_path.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _instant = Duration(milliseconds: 1);
const Duration _lift = Duration(milliseconds: 240);

/// Completes `task0`, whose copy is about to leave, and gives how long it is in
/// the air.
Future<Duration> _takeOff(WidgetTester tester) async {
  await clickOn(tester, cardPart('task0', 'box'));
  await waitForDatabase(tester);
  final way = copyOf(tester, 'task0').topLeft - slotOf(tester, 'task0').topLeft;
  return flightDuration(way.distance);
}

void main() {
  for (final tone in Tone.values) {
    testWidgets('the copy is lifted from the board until 62% of the way: '
        '${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await pumpDay(tester, tasks: tasksInARow(TaskStatus.todo, 1), tone: tone);
      final time = await _takeOff(tester);
      Color? ground() => groundOf(tester, flyingCopy('task0'));
      expect(ground(), colors.bg2);

      await tester.pump(_lift * 0.5);
      expect(ground(), isNot(anyOf(colors.bg2, colors.bg3)));
      await tester.pump(_lift * 0.5 - const Duration(milliseconds: 10));
      expect(ground(), isNot(colors.bg3));
      await tester.pump(const Duration(milliseconds: 10));
      expect(ground(), colors.bg3);

      await tester.pump(time * liftedShare - _lift - _instant);
      expect(ground(), colors.bg3);
      await tester.pump(_instant * 2);
      await tester.pump(_lift * 0.5);
      expect(ground(), isNot(anyOf(colors.bg2, colors.bg3)));
    });
  }

  testWidgets('it takes neither the mouse nor the focus, and the screen reader '
      'does not know of it', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.todo, 2));
    await _takeOff(tester);
    await tester.pump(const Duration(milliseconds: 30));

    final over = tester.hitTestOnBinding(copyOf(tester, 'task0').center);
    final copy = tester.renderObject(flyingCopy('task0'));
    expect(over.path.map((entry) => entry.target), isNot(contains(copy)));
    expect(find.semantics.byLabel(RegExp('reabrir')), findsOne);
    for (var tabs = 0; tabs < 40; tabs++) {
      await pressTab(tester);
      expect(hasFocus(tester, flyingCopy('task0')), isFalse);
    }
    semantics.dispose();
  });

  testWidgets('the Tab gets to a card whose copy is still in the air', (
    tester,
  ) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.todo, 1));
    await _takeOff(tester);
    await tester.pump(const Duration(milliseconds: 30));

    var tabs = 0;
    while (!hasFocus(tester, cardPart('task0')) && tabs++ < 40) {
      await pressTab(tester);
    }

    expect(hasFocus(tester, cardPart('task0')), isTrue);
    expect(flyingCopy('task0'), findsOneWidget);
  });

  testWidgets('a card that is not seen yet takes no click', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 1),
    );
    await _takeOff(tester);

    await tester.tapAt(
      slotOf(tester, 'task0').center,
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryButton,
    );
    await tester.pump(wholeFlight);

    expect(container.read(openLayerProvider), isNull);
    expectAllLanded(tester, container);
  });
}
