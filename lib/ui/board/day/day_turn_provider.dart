import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/day/day_turn_motion.dart';
import 'package:terminasks/ui/board/day/day_turn_notices.dart';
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

/// Whether the day is turning on the screen: the keys, the form and the drag
/// wait until it is not.
final NotifierProvider<DayTurnNotifier, bool> dayTurnProvider =
    NotifierProvider(DayTurnNotifier.new);

/// Turns the day when the clock gets to another one: takes what was left open
/// to the late ones of the new today, opens it if the old one was open, and
/// tells it. A turn that is seen is also heard, whatever is on the screen.
///
/// The stage of the board only moves what this asks for, and never holds the
/// write for long. With the form open, another day open or a card in the air,
/// nothing moves: the open day stays.
class DayTurnNotifier extends Notifier<bool> {
  // How much longer than it should take a movement is waited for.
  static const Duration _patience = Duration(seconds: 1);

  // The longest that the movements take: with motion reduced they take none.
  static const TerminalMotion _times = TerminalMotion(isReduced: false);

  DayTurnMotion? _motion;
  DayTurnNotices? _notices;
  bool _isAtWork = false;

  @override
  bool build() => false;

  /// Follows the clock from now on, for as long as somebody listens to this.
  /// The shell of the app asks for it: without it, no day turns.
  void follow() {
    if (_notices != null) {
      return;
    }
    ref
      ..listen(nowProvider, (_, _) => _check())
      ..listen(draggingProvider, (_, isDragging) {
        if (!isDragging) {
          // The stage hears it too, and puts the card in its place before.
          scheduleMicrotask(_check);
        }
      });
    // After the clock, which so hears first that the window is seen: a turn
    // that begins then is told in place of the one that waits.
    final notices = _notices = DayTurnNotices(ref, isTurning: () => _isAtWork);
    ref.onDispose(notices.dispose);
    // The day may have turned while the app opened, and then the clock would
    // only tell it a minute later.
    scheduleMicrotask(_check);
  }

  /// The stage [motion] is on the screen.
  void attach(DayTurnMotion motion) => _motion = motion;

  /// The stage [motion] leaves the screen. Another one may already be there.
  void detach(DayTurnMotion motion) {
    if (identical(_motion, motion)) {
      _motion = null;
    }
  }

  /// Turns the day if the clock is on another one, unless something is in the
  /// hand: then it does so once that is back, or saved where it was left. The
  /// other week that a sunday opens would end the drag of a block.
  void _check() {
    if (!ref.mounted || _isAtWork || ref.read(draggingProvider)) {
      return;
    }
    final day = Day.of(ref.read(nowProvider));
    if (day != ref.read(todayProvider)) {
      unawaited(_turnTo(day));
    }
  }

  Future<void> _turnTo(Day day) async {
    _isAtWork = true;
    try {
      if (day.isBefore(ref.read(todayProvider))) {
        _goBackTo(day);
      } else {
        await _goOnTo(day);
      }
    } finally {
      _isAtWork = false;
      if (ref.mounted) {
        state = false;
      }
    }
    // The clock may have got to yet another day meanwhile.
    _check();
  }

  /// The clock was put back: nothing is late because of that.
  void _goBackTo(Day day) {
    final isSeen = _isTodaySeen();
    ref.read(todayProvider.notifier).turnTo(day);
    if (isSeen) {
      ref.read(openDayProvider.notifier).turnTo(day);
    }
  }

  Future<void> _goOnTo(Day day) async {
    final isSeen = _isTodaySeen();
    if (isSeen) {
      ref.read(playSoundProvider)(AppSound.dayTurn);
    }
    if (isSeen && _motion != null) {
      state = true;
      await _letLeave(day);
      if (!ref.mounted) {
        return;
      }
    }
    // It also makes `day` the today of the app.
    final outcome = await ref.read(taskActionsProvider).rollOver(day);
    if (!ref.mounted) {
      return;
    }
    // Without a stage a form may have been opened while the write waited.
    if (isSeen && ref.read(openLayerProvider) is! TaskFormLayer) {
      await _open(day, [for (final task in outcome.moved) task.id]);
    }
    if (ref.mounted) {
      _notices?.tell(outcome);
    }
  }

  /// Whether the board, or the agenda, shows today, with nothing over it or on
  /// its way that has to stay as it is.
  bool _isTodaySeen() {
    return ref.read(openDayProvider) == ref.read(todayProvider) &&
        ref.read(openLayerProvider) is! TaskFormLayer &&
        ref.read(cardFlightsProvider).isEmpty;
  }

  /// Takes what is open on the board to the tab of [day], and waits for it.
  Future<void> _letLeave(Day day) async {
    if (ref.read(openLayerProvider) is MonthCalendarLayer) {
      ref.read(openLayerProvider.notifier).finish();
    }
    final columns = ref.read(boardPictureProvider).columns ?? const [];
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
    if (ref.read(openDayProvider) == day) {
      return;
    }
    final arrival = _motion?.arrive(late);
    ref.read(openDayProvider.notifier).turnTo(day);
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
