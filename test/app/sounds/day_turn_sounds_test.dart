import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/input/click_on.dart';
import '../../support/motion/day_scene.dart';
import '../../support/motion/flying_cards.dart';
import '../../support/motion/last_minute.dart';
import '../../support/motion/reduce_motion.dart';
import '../../support/motion/trip_scene.dart';
import '../../support/platform/window_visibility.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_week.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/steps/day_turn_steps.dart';
import '../../support/sound/test_moments.dart';

const AppSound _dayTurn = AppSound.dayTurn;
const AppSound _arrival = AppSound.lateArrival;

const int _many = 30;

const Duration _frame = Duration(milliseconds: 16);

void _hideAll(ProviderContainer container) {
  container.read(boardFilterProvider.notifier).search('nenhuma assim');
}

void _deleteFirst(ProviderContainer container) {
  unawaited(container.read(taskActionsProvider).remove('old0'));
}

void main() {
  testMoments('dayTurn', dayTurnSteps);

  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  // What today's app does and was not measured.
  for (final (name, view, act)
      in <(String, AppView, void Function(WidgetTester))>[
        ('in the agenda', AppView.agenda, (_) {}),
        ('in the heatmap', AppView.heatmap, (_) {}),
        ('with the window hidden', AppView.board, hideWindow),
        ('with motion reduced', AppView.board, reduceMotion),
      ]) {
    testWidgets('$name the turn is heard, and no card arrives', (tester) async {
      final (container, clock) = await pumpLastMinute(
        tester,
        view: view,
        playSound: sounds.play,
      );
      act(tester);
      await tester.pump();

      await clock.pass(tester, midnight);
      await waitForDatabase(tester);
      expect(container.openCode, friday.code);
      expect(sounds.asked, [_dayTurn]);

      showWindow(tester);
      await settleTurn(tester);
      expect(sounds.asked, [_dayTurn]);
      await letNoticesLeave(tester);
    });
  }

  testWidgets('the turn is heard as it begins, and each of thirty late cards '
      'as it gets to its place, 70 ms after the one before', (tester) async {
    final (container, clock) = await pumpLastMinute(
      tester,
      tasks: tasksOn(today, TaskStatus.todo, _many, 'old'),
      playSound: sounds.play,
    );
    await strike(tester, clock);
    expect(sounds.asked, [_dayTurn]);

    await letLeave(tester, count: _many);
    await letDayIn(tester);
    await tester.pump(lateDelay);
    await tester.pump(Duration.zero);
    await tester.pump(flyIn - instant);
    expect(sounds.asked, [_dayTurn]);
    await tester.pump(instant);
    await tester.pump(Duration.zero);
    for (var count = 1; count <= _many; count++) {
      expect(sounds.asked, [
        _dayTurn,
        for (var i = 0; i < count; i++) _arrival,
      ]);
      await tester.pump(arriveStep - instant);
      expect(sounds.asked, hasLength(1 + count));
      await tester.pump(instant);
      await tester.pump(Duration.zero);
    }

    await settleTurn(tester);
    expect(sounds.asked, hasLength(1 + _many));
    expectAllLanded(tester, container);
    await letNoticesLeave(tester);
  });

  testWidgets('a late task that the filter hides does not arrive', (
    tester,
  ) async {
    final [first, hidden] = tasksOn(today, TaskStatus.todo, 2, 'old');
    final shown = first.copyWith(title: 'Podar a roseira');
    final (container, clock) = await pumpLastMinute(
      tester,
      tasks: [shown, hidden],
      playSound: sounds.play,
    );
    container.read(boardFilterProvider.notifier).search('roseira');
    await waitUntilStill(tester);
    sounds.clear();

    await strike(tester, clock);
    await settleTurn(tester);

    expect(sounds.asked, [_dayTurn, _arrival]);
    await letNoticesLeave(tester);
  });

  for (final (name, act, heard)
      in <(String, void Function(ProviderContainer), List<AppSound>)>[
        ('a search hides both', _hideAll, []),
        ('one is deleted', _deleteFirst, [AppSound.delete, _arrival]),
      ]) {
    testWidgets('only a late card that gets to its place arrives, when $name '
        'on their way', (tester) async {
      final (container, clock) = await pumpLastMinute(
        tester,
        playSound: sounds.play,
      );
      await strike(tester, clock);
      await letLeave(tester);
      await letDayIn(tester);
      await tester.pump(lateDelay);
      await tester.pump(flyIn * 0.3);
      expect(cardPart('old0'), findsOneWidget);

      act(container);
      await waitForDatabase(tester);
      // Frame by frame: the card that goes away does so before it would arrive.
      for (var gone = Duration.zero; gone < flyIn; gone += _frame) {
        await tester.pump(_frame);
      }
      await settleTurn(tester);

      expect(cardPart('old0'), findsNothing);
      expect(sounds.asked, [_dayTurn, ...heard]);
      expectAllLanded(tester, container);
      await letNoticesLeave(tester);
    });
  }

  testWidgets('with a card in the air only its landing is heard', (
    tester,
  ) async {
    final (_, clock) = await pumpLastMinute(tester, playSound: sounds.play);
    await clickOn(tester, cardPart('old0', 'box'));
    await waitForDatabase(tester);
    expect(sounds.asked, [AppSound.fly]);

    await strike(tester, clock);
    await settleTurn(tester);

    expect(sounds.asked, [AppSound.fly, AppSound.complete]);
    await letNoticesLeave(tester);
  });

  testWidgets('late cards that are left behind on their way do not '
      'arrive', (tester) async {
    final (container, clock) = await pumpLastMinute(
      tester,
      playSound: sounds.play,
    );
    await strike(tester, clock);
    await letLeave(tester);
    await letDayIn(tester);
    await tester.pump(lateDelay);
    await tester.pump(flyIn * 0.3);

    await clickOn(tester, weekPart('day:${saturday.code}'));
    await settleTurn(tester);

    expect(container.openCode, saturday.code);
    expect(sounds.asked, [_dayTurn, AppSound.navigate]);
    await letNoticesLeave(tester);
  });
}
