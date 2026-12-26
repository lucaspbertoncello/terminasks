import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/day/day_turn_motion.dart';
import 'package:terminasks/ui/board/day/day_turn_notices.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';
import 'package:terminasks/ui/clock/now_provider.dart';
import 'package:terminasks/ui/shell/dragging_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// Who turns the day. Only the shell of the app knows it: whoever waits for a
/// turn to end reads `dayTurningProvider`.
final Provider<DayTurn> dayTurnProvider = Provider(DayTurn.new);

/// Turns the day when the clock gets to another one: takes what was left open
/// to the late ones of the new today, opens it if the old one was open, and
/// tells it. A turn that is seen is also heard, whatever is on the screen.
///
/// The stage of the board only moves what this asks for, and never holds the
/// write for long. With the form open, another day open or a card in the air,
/// nothing moves: the open day stays.
class DayTurn {
  /// Creates it over the providers of the app. It does nothing before [follow].
  DayTurn(this._ref);

  // How much longer than it should take a movement is waited for.
  static const Duration _patience = Duration(seconds: 1);

  // The longest that the movements take: with motion reduced they take none.
  static const TerminalMotion _times = TerminalMotion(isReduced: false);

  final Ref _ref;

  DayTurnNotices? _notices;
  bool _isAtWork = false;

  DayTurningNotifier get _turning => _ref.read(dayTurningProvider.notifier);

  // Asked each time: the stage may leave the screen in the middle of a turn.
  DayTurnMotion? get _motion => _turning.motion();

  /// Follows the clock from now on, for as long as somebody listens to
  /// [dayTurnProvider]. The shell of the app asks for it: without it, no day
  /// turns.
  void follow() {
    if (_notices != null) {
      return;
    }
    _ref
      ..listen(nowProvider, (_, _) => _check())
      ..listen(draggingProvider, (_, isDragging) {
        if (!isDragging) {
          // The stage hears it too, and puts the card in its place before.
          scheduleMicrotask(_check);
        }
      });
    // After the clock, which so hears first that the window is seen: a turn
    // that begins then is told in place of the one that waits.
    final notices = _notices = DayTurnNotices(_ref, isTurning: () => _isAtWork);
    _ref.onDispose(notices.dispose);
    // The day may have turned while the app opened, and then the clock would
    // only tell it a minute later.
    scheduleMicrotask(_check);
  }

  /// Turns the day if the clock is on another one, unless something is in the
  /// hand: then it does so once that is back, or saved where it was left. The
  /// other week that a sunday opens would end the drag of a block.
  void _check() {
    if (!_ref.mounted || _isAtWork || _ref.read(draggingProvider)) {
      return;
    }
    final day = Day.of(_ref.read(nowProvider));
    if (day != _ref.read(todayProvider)) {
      unawaited(_turnTo(day));
    }
  }

  Future<void> _turnTo(Day day) async {
    _isAtWork = true;
    try {
      if (day.isBefore(_ref.read(todayProvider))) {
        _goBackTo(day);
      } else {
        await _goOnTo(day);
      }
    } finally {
      _isAtWork = false;
      if (_ref.mounted) {
        _turning.end();
      }
    }
    // The clock may have got to yet another day meanwhile.
    _check();
  }

  /// The clock was put back: nothing is late because of that.
  void _goBackTo(Day day) {
    final isSeen = _isTodaySeen();
    _ref.read(todayProvider.notifier).turnTo(day);
    if (isSeen) {
      _ref.read(openDayProvider.notifier).turnTo(day);
    }
  }

  Future<void> _goOnTo(Day day) async {
    final isSeen = _isTodaySeen();
    if (isSeen) {
      _ref.read(playSoundProvider)(AppSound.dayTurn);
      final hasStage = _motion != null;
      // The other views have no stage. In the agenda, which the year may give
      // way to, a block taken before the turn is saved would be lost.
      if (hasStage || _ref.read(viewProvider) != AppView.board) {
        _turning.begin();
      }
      if (hasStage) {
        await _letLeave(day);
        if (!_ref.mounted) {
          return;
        }
      }
    }
    // It also makes `day` the today of the app.
    final outcome = await _ref.read(taskActionsProvider).rollOver(day);
    if (!_ref.mounted) {
      return;
    }
    // Where the turn did not begin on the screen, a form may have been opened
    // while the write waited.
    if (isSeen && _ref.read(openLayerProvider) is! TaskFormLayer) {
      await _open(day, [for (final task in outcome.moved) task.id]);
    }
    if (_ref.mounted) {
      _notices?.tell(outcome);
    }
  }

  /// Whether the view on screen shows today, with nothing over it or on its way
  /// that has to stay as it is.
  bool _isTodaySeen() {
    return _ref.read(openDayProvider) == _ref.read(todayProvider) &&
        _ref.read(openLayerProvider) is! TaskFormLayer &&
        _ref.read(cardFlightsProvider).isEmpty;
  }

  /// Takes what is open on the board to the tab of [day], and waits for it.
  Future<void> _letLeave(Day day) async {
    if (_ref.read(openLayerProvider) is MonthCalendarLayer) {
      _ref.read(openLayerProvider.notifier).finish();
    }
    final columns = _ref.read(boardPictureProvider).columns ?? const [];
    final ids = [
      for (final task in columns.expand((column) => column.tasks))
        if (task.status != TaskStatus.done && !task.isRoutine) task.id,
    ];
    final time =
        _times.flyAway + _lastWait(_times.flyAwayStep, count: ids.length);
    await _waitFor(_motion?.leave(ids, to: day), time);
  }

  /// Opens [day], where the tasks [late] arrive, and waits for them. If it was
  /// opened meanwhile, they are just there.
  Future<void> _open(Day day, List<String> late) async {
    if (_ref.read(openDayProvider) == day) {
      return;
    }
    final arrival = _motion?.arrive(late);
    _ref.read(openDayProvider.notifier).turnTo(day);
    final time =
        _times.dayInDelay +
        _times.flyInDelay +
        _times.flyIn +
        _lastWait(_times.flyInStep, count: late.length);
    await _waitFor(arrival, time);
  }

  /// What the last of [count] cards waits, each one a [step] after the other.
  Duration _lastWait(Duration step, {required int count}) {
    return count == 0 ? Duration.zero : step * (count - 1);
  }

  /// Waits for [movement], which takes [time], but not for one that never ends.
  Future<void> _waitFor(Future<void>? movement, Duration time) async {
    await movement?.timeout(time + _patience, onTimeout: () {});
  }
}
