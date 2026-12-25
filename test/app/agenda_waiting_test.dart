import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/fakes/slow_tasks_repository.dart';
import '../support/fakes/watched_tasks_repository.dart';
import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

const Size _smallest = Size(980, 640);
const Duration _delay = Duration(milliseconds: 300);

final Day _today = Day(2026, 12, 24);
final Day _nextFriday = Day(2027, 1, 1);

String _weekText(WidgetTester tester) {
  final text = find.descendant(
    of: find.byKey(const ValueKey('weekText')),
    matching: find.byType(Text),
  );
  return tester.widget<Text>(text).data ?? '';
}

/// The agenda of today with the two strips, whose next readings take [_delay].
Future<void> _pumpSlow(WidgetTester tester) async {
  final delay = ReadingDelay();
  await pumpAgendaDay(
    tester,
    tasks: [
      ...twoStrips(),
      timedTask('next', start: 14, end: 15, day: _nextFriday),
    ],
    physicalSize: _smallest,
    overrides: [slowTasksRepository(delay)],
  );
  delay.time = _delay;
}

void main() {
  testWidgets('until the other week comes, the agenda is the one that was, and '
      'the new one comes at once, with 14:00 in its place', (tester) async {
    await _pumpSlow(tester);
    await turnWheel(tester, agendaSight(tester).center, const Offset(0, 558));
    final before = _weekText(tester);
    final place = twoOClock(tester);
    expect(place, closeTo(agendaSight(tester).top, 12));
    final wide = tester.getSize(agendaDay(_today)).width;

    tester.container().read(openDayProvider.notifier).open(_nextFriday);
    for (var time = Duration.zero; time < _delay * 2; time += _delay ~/ 10) {
      await tester.pump(_delay ~/ 10);
      expect(twoOClock(tester), place);
      final isOld = _weekText(tester) == before;
      expect(agendaChip('any0'), isOld ? findsOneWidget : findsNothing);
      expect(agendaBlock('next'), isOld ? findsNothing : findsOneWidget);
      expect(agendaScroll(tester).pixels, isOld ? 558 : 352);
      if (time < _delay ~/ 2) {
        expect(isOld, isTrue);
        expect(tester.getSize(agendaDay(_today)).width, wide);
      }
    }

    expect(_weekText(tester), isNot(before));
    expect(
      tester.getSize(agendaDay(_nextFriday)).width,
      greaterThan(tester.getSize(agendaDay(Day(2026, 12, 31))).width),
    );
  }, variant: onWindows);

  testWidgets('meanwhile nothing in it opens or is completed, by the mouse or '
      'by the keyboard', (tester) async {
    await _pumpSlow(tester);
    final container = tester.container();
    container.read(openDayProvider.notifier).open(_nextFriday);
    await tester.pump(_delay ~/ 2);

    container.read(cardFocusProvider('any0')).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await clickOn(tester, agendaChip('any0', 'title'));
    await clickOn(tester, agendaChip('any0', 'box'));
    await clickOn(tester, agendaDay(_today));
    await tester.pump();

    expect(container.read(openLayerProvider), isNull);
    expect(container.read(openDayProvider), _nextFriday);
    await tester.pump(_delay);
    await openInAgenda(tester, _today);
    await tester.pump(_delay);
    await waitForDatabase(tester);
    expect(find.bySemanticsLabel(RegExp('^Reabrir')), findsNothing);
    expect(agendaChip('any0'), findsOneWidget);
  }, variant: onWindows);

  testWidgets(
    'meanwhile the keys walk nowhere and act on no task, and what gets '
    'the focus is not selected',
    (tester) async {
      await _pumpSlow(tester);
      final container = tester.container();
      container.read(selectedTaskProvider.notifier).select('late0');
      container.read(openDayProvider.notifier).open(_nextFriday);
      await tester.pump(_delay ~/ 2);

      for (final character in ['j', 'G', 'd', 'e']) {
        await pressCharacter(tester, character);
      }
      container.read(cardFocusProvider('any0')).requestFocus();
      await tester.pump();

      expect(hasFocus(tester, agendaChip('any0')), isTrue);
      expect(container.read(selectedTaskProvider), 'late0');
      expect(container.read(openLayerProvider), isNull);
      await tester.pump(_delay);
      await waitForDatabase(tester);
      await pressCharacter(tester, 'j');
      expect(container.read(selectedTaskProvider), 'next');
    },
    variant: onWindows,
  );

  testWidgets('with a failure that stays, another week opens, empty, and its '
      'days answer', (tester) async {
    await pumpAgendaDay(
      tester,
      overrides: [
        categoriesProvider.overrideWith(
          (ref) => Stream.error(StateError('broken')),
        ),
      ],
    );
    final before = _weekText(tester);

    await openInAgenda(tester, _nextFriday);

    expect(_weekText(tester), isNot(before));
    expect(find.byKey(const ValueKey('failure')), findsOneWidget);
    final monday = Day(2026, 12, 28);
    await clickOn(tester, agendaDay(monday));
    expect(tester.container().read(openDayProvider), monday);
  }, variant: onWindows);

  testWidgets('before the first reading the hours are empty, and a failure is '
      'told in the bar', (tester) async {
    final lists = StreamController<List<Task>>.broadcast();
    addTearDown(lists.close);
    await pumpAgendaDay(
      tester,
      overrides: [watchedTasksRepository(answer: () => lists.stream)],
    );
    final failure = find.byKey(const ValueKey('failure'));
    expect(find.byKey(const ValueKey('hours')), findsOneWidget);
    expect(failure, findsNothing);

    lists.add([sampleTask()]);
    await waitForDatabase(tester);
    expect(agendaBlock('t1'), findsOneWidget);

    lists.addError(StateError('broken'));
    await waitForDatabase(tester);
    expect(failure, findsOneWidget);
    expect(agendaBlock('t1'), findsNothing);
    expect(find.byKey(const ValueKey('hours')), findsOneWidget);

    lists.add([sampleTask()]);
    await waitForDatabase(tester);
    expect(failure, findsNothing);
    expect(agendaBlock('t1'), findsOneWidget);
  }, variant: onWindows);
}
