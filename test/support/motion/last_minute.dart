import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../clock/moved_clock.dart';
import '../pump/pump_day.dart';
import '../sound/play_nothing.dart';
import 'day_scene.dart';
import 'trip_scene.dart';

/// The last minute of the open day of [pumpLastMinute].
final DateTime lastMinute = DateTime(2026, 12, 24, 23, 59);

/// The first minute of the next day.
final DateTime midnight = DateTime(2026, 12, 25);

/// How much later each card leaves than the one before it.
const Duration leaveStep = Duration(milliseconds: 55);

/// How much later each card arrives than the one before it.
const Duration arriveStep = Duration(milliseconds: 70);

/// How long after the cards of the new day the late ones begin to come.
const Duration lateDelay = Duration(milliseconds: 260);

/// How long a late card takes from the tab to its place.
const Duration flyIn = Duration(milliseconds: 640);

/// How long the ring of a late card takes to fade.
const Duration lateRing = Duration(milliseconds: 900);

/// Less than any movement, and enough for what ended to be told.
const Duration instant = Duration(milliseconds: 1);

/// What the turn of [lastTasks] says.
const String turnText = 'virou o dia: 2 tarefas foram para atrasado';

/// `old0` to do and `old1` under way on [today], which also has `done0` done,
/// and `new0` to do on [friday].
final List<Task> lastTasks = [
  ...tasksOn(today, TaskStatus.todo, 1, 'old'),
  tasksOn(today, TaskStatus.doing, 2, 'old').last,
  ...tasksOn(today, TaskStatus.done, 1, 'done'),
  ...tasksOn(friday, TaskStatus.todo, 1, 'new'),
];

/// Shows the whole app at [lastMinute], or at the [start], with [tasks], which
/// are [lastTasks] when they are not given, and the clock that the test moves.
/// Some of the tasks were [removed] from their day. It is on [view], and the
/// heatmap shows [heatChoice]. The sounds go to [playSound].
Future<(ProviderContainer, MovedClock)> pumpLastMinute(
  WidgetTester tester, {
  List<Task>? tasks,
  List<RoutinePart> parts = const [],
  Set<String> removed = const {},
  List<Category>? categories,
  DateTime? start,
  AppView view = AppView.board,
  HeatChoice heatChoice = const HeatChoice(),
  SoundPlayer playSound = playNothing,
  List<Override> overrides = const [],
}) async {
  final clock = MovedClock(start ?? lastMinute);
  final container = await pumpDay(
    tester,
    tasks: tasks ?? lastTasks,
    parts: parts,
    removed: removed,
    categories: categories,
    readNow: clock.read,
    heatChoice: heatChoice,
    playSound: playSound,
    overrides: [initialViewProvider.overrideWithValue(view), ...overrides],
  );
  return (container, clock);
}

/// Takes the clock to [midnight], and shows the first instant of what comes of
/// it.
Future<void> strike(WidgetTester tester, MovedClock clock) async {
  clock.reach(tester, midnight);
  await tester.pump();
}

/// Lets the last of the [count] cards that leave get to the tab, and the new
/// day open: its cards still wait for the ones of before to go.
Future<void> letLeave(WidgetTester tester, {int count = 2}) async {
  await tester.pump(dayFlight + leaveStep * (count - 1) + instant);
  await waitForDatabase(tester);
}

/// Lets the cards of the new day begin to come in.
Future<void> letDayIn(WidgetTester tester) => tester.pump(dayInDelay);

/// Lets the turn go on to its end, with nothing left on its way.
Future<void> settleTurn(WidgetTester tester) async {
  for (var second = 0; second < 5; second++) {
    await tester.pump(const Duration(milliseconds: 500));
    await waitForDatabase(tester);
  }
}

/// Lets the notices of the turn leave, with their timers.
Future<void> letNoticesLeave(WidgetTester tester) {
  return tester.pump(const Duration(seconds: 8));
}

/// What the tests of the turn of the day ask of the app.
extension TurnScene on ProviderContainer {
  /// Whether the day is turning on the screen.
  bool get isTurning => read(dayTurningProvider);

  /// The code of the open day.
  String get openCode => read(openDayProvider).code;

  /// What each toast on the screen says.
  List<String> get toasts {
    return [for (final toast in read(toastProvider)) toast.text];
  }
}
