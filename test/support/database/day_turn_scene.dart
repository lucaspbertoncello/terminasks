import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/day/day_turn_provider.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/clock/now_provider.dart';

import '../fakes/fake_now.dart';
import '../oracle/measured_moment.dart';
import '../routines/water_category.dart';
import 'actions_scene.dart';
import 'board_container.dart';

/// The board of 24/12/2026, with no screen, whose day turns with a clock that
/// the test moves.
final class DayTurnScene {
  DayTurnScene._(this.board);

  /// Creates the scene with [tasks], and with the routines that have [parts],
  /// and follows the clock, which begins at [start] when it is given, as the
  /// shell of the app does.
  static Future<DayTurnScene> of(
    List<Task> tasks, {
    List<RoutinePart> parts = const [],
    DateTime? start,
    List<Override> overrides = const [],
  }) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final board = await ActionsScene.of(
      tasks,
      parts: parts,
      categories: parts.isEmpty ? null : [waterCategory],
      overrides: [
        nowProvider.overrideWith(() => FakeNow(start ?? measuredMoment)),
        ...overrides,
      ],
    );
    await boardLoaded(board.container);
    board.container
      ..listen(dayTurnProvider, (_, _) {})
      ..read(dayTurnProvider).follow();
    return DayTurnScene._(board);
  }

  /// The board whose day turns.
  final ActionsScene board;

  /// The providers of the board.
  ProviderContainer get container => board.container;

  /// The day it is, as the screen knows it.
  Day get today => container.read(todayProvider);

  /// The day on the screen.
  Day get openDay => container.read(openDayProvider);

  /// Whether the day is turning on the screen.
  bool get isTurning => container.read(dayTurningProvider);

  /// Takes the clock to [moment], and does not wait for what comes of it.
  void go(DateTime moment) {
    (container.read(nowProvider.notifier) as FakeNow).reach(moment);
  }

  /// Takes the clock to [moment], and waits for what comes of it.
  Future<void> reach(DateTime moment) async {
    go(moment);
    await settle();
  }

  /// Waits for what was asked of the database, and for what comes of it.
  Future<void> settle() async {
    await pumpEventQueue();
    await container.read(writeQueueProvider).settled;
    await pumpEventQueue();
  }
}
